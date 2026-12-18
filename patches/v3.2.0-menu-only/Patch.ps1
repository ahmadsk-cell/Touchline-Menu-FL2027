param([string]$SiderDir, [switch]$Restore, [string]$BackupDirectory)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
function Assert-GameClosed {
    if(Get-Process -Name FL_2026,FL_2027,sider -ErrorAction SilentlyContinue){
        throw 'Close Football Life and Sider before applying or restoring this patch.'
    }
}
function Get-FileDigest([string]$Path){
    if(!(Test-Path -LiteralPath $Path -PathType Leaf)){throw "Missing file: $Path"}
    $algorithm=[Security.Cryptography.SHA256]::Create()
    $stream=[IO.File]::OpenRead($Path)
    try {return [BitConverter]::ToString($algorithm.ComputeHash($stream)).Replace('-','').ToLowerInvariant()}
    finally {$stream.Dispose();$algorithm.Dispose()}
}
function Assert-LocalItem([string]$Path){
    if((Get-Item -LiteralPath $Path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){
        throw "Linked path detected. No changes made: $Path"
    }
}
function Resolve-PatchPath([string]$Value){
    if(!$Value.Trim().Trim('"')){throw 'Please provide a full folder path.'}
    return [IO.Path]::GetFullPath($Value.Trim().Trim('"')).TrimEnd('\','/')
}
Write-Host 'Touchline Menu v3.2.0 | Floodlights and menu-only badge lighting | FL26 and FL27'
Assert-GameClosed
if(!$SiderDir){$SiderDir=Read-Host 'Full path to SiderAddons'}
$root=Resolve-PatchPath $SiderDir
$ini=Join-Path $root 'sider.ini'
if(!(Test-Path -LiteralPath $ini -PathType Leaf)){throw 'Select the SiderAddons folder containing sider.ini.'}
Assert-LocalItem $root
$years=@('26','27' | Where-Object {Test-Path -LiteralPath (Join-Path (Split-Path -Parent $root) "FL_20$_.exe") -PathType Leaf})
if($years.Count -ne 1){throw 'Expected a single FL_2026.exe or FL_2027.exe in the game folder.'}
$year=$years[0]
$base=Join-Path $root 'TouchlineMenu-backups'
if(Test-Path -LiteralPath $base){Assert-LocalItem $base}
$common='livecpk\TouchlinePrologue2\common'
$bg="$common\menu\system\systemBg_tex"
$light='modules\TouchlineLight.lua'
$spec=@{}
if($year -eq '26'){
    $spec[$light]=@('288714a8b6dbc85bdd8ab867eacdff3a6deff1bb47707ad7e1c54ab4b1e545ed','6113fae210eda7d809a2a32b963b11d02466610977065934aee87eacdfad93bb')
    $spec["$bg\systemBgMlFavoritePlayers.bin"]=@('7fa32a07ca06ea6dfe35eae71a5eab542607bf58a467a1725a4b6fbbed820e62','ae3a6d0df04d20f48e49291f49d83ae17c65e250dd96716f8b00e5d92a17296d')
    $spec["$common\script\flow\Common\CmnModeMatchMenu.json"]=@('','427aedd08272916b5c00bf5b1f70af65fb1e69ce0cfcc2c602d59d0eab0d829e')
}else{
    $spec[$light]=@('c26664982157bf9013315801a7ce99ba7f846d3fa32c916467213b99069d460d','a09d9cbe4a494fa3c5bdd939ac2f58cfab3527f31009b7b275fecc016102a2bd')
    $spec["$bg\systemBgDefaultMenu.bin"]=@('','d6d9532191f2ddf2334cc2a8c7d97425d004acf1c52bf41d96d3504cff7d8c94')
}
function Read-Current([string]$File){
    if(!(Test-Path -LiteralPath $File)){return ''}
    Assert-LocalItem $File
    return Get-FileDigest $File
}
function Get-Target([string]$Key){
    if(!$spec.ContainsKey($Key)){throw 'Invalid patch entry.'}
    $p=$root
    foreach($part in $Key.Split('\')){
        $p=Join-Path $p $part
        if(Test-Path -LiteralPath $p){Assert-LocalItem $p}
    }
    return $p
}
$plan=@()
if($Restore){
    if(!$BackupDirectory){$BackupDirectory=Read-Host 'Full backup folder printed by Patch.cmd'}
    $backup=Resolve-PatchPath $BackupDirectory
    if((Split-Path -Parent $backup) -ne $base -or (Split-Path -Leaf $backup) -notmatch '^(FloodlightsPatch|MenuOnlyLight)-\d{8}-\d{6}-\d{3,6}$'){throw 'Choose the matching patch backup under TouchlineMenu-backups.'}
    Assert-LocalItem $backup
    if((Split-Path -Leaf $backup) -like 'MenuOnlyLight-*'){
        $keys=@($light)
    }else{
        $info=Get-Content -LiteralPath (Join-Path $backup 'receipt.json') -Raw | ConvertFrom-Json
        if($info.year -ne $year){throw 'Different game version in backup.'}
        $keys=@($info.files | ForEach-Object {$_.path} | Sort-Object -Unique)
        if(!$keys.Count){throw 'Missing patch entries.'}
    }
}else{
    $settings=[IO.File]::ReadAllText($ini)
    if($settings -notmatch '(?im)^\s*cpk\.root\s*=\s*"\.[\\/]livecpk[\\/]TouchlinePrologue2"' -or (Read-Current (Join-Path $root "$common\menu\general\matchMenu.bin")) -ne '55c9e28511d4b2a541bf8c474709f25ff34dc807dbb5ae5ef92508c2f322a398'){
        throw 'Could not verify the active Touchline v3.2.0 menu. Use the full installer.'
    }
    if($settings -notmatch '(?im)^\s*lua\.module\s*=\s*"(?:\.[\\/])?TouchlineLight\.lua"'){
        $spec.Remove($light)
        Write-Output 'Badge lighting stays disabled.'
    }elseif((Read-Current (Join-Path $root 'modules\TouchlineLight.dll')) -ne '97e37c6822d114576f982f6e53943b209f8dfc38440cc70a4901930d5cb0fb20'){
        throw 'Unexpected lighting DLL. Use the full installer.'
    }
    $keys=@($spec.Keys | Sort-Object)
    $backup=Join-Path $base ('FloodlightsPatch-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    if(Test-Path -LiteralPath $backup){throw 'Backup already exists. Retry in a moment.'}
}
foreach($key in $keys){
    $target=Get-Target $key
    $before,$after=$spec[$key]
    $source=Join-Path $PSScriptRoot ("FL$year\"+(Split-Path -Leaf $key))
    if($Restore){
        $before,$after=$after,$before
        $source=Join-Path $backup "files\$key"
    }
    $now=Read-Current $target
    if($now -eq $after){continue}
    if($now -ne $before){throw "Unexpected or modified file. No changes made. $target"}
    if($after -and (Read-Current $source) -ne $after){throw "Patch or backup checksum failed. $source"}
    $plan+=@{path=$key;target=$target;source=$source;before=$before;after=$after}
}
if(!$plan.Count){Write-Output 'Already up to date. No changes needed.';return}
$work=if($Restore){Join-Path $backup ('undo-'+[guid]::NewGuid().ToString('N'))}else{$backup}
[IO.Directory]::CreateDirectory($work) | Out-Null
Write-Output "Backup: $backup"
foreach($op in $plan){
    $op.saved=Join-Path $work ('files\'+$op.path)
    $op.temp=Join-Path $work (Split-Path -Leaf $op.path)
    if($op.before){
        [IO.Directory]::CreateDirectory((Split-Path -Parent $op.saved)) | Out-Null
        [IO.File]::Copy($op.target,$op.saved,$false)
        if((Get-FileDigest $op.saved) -ne $op.before){throw 'Backup verification failed.'}
    }
    if($op.after){
        [IO.File]::Copy($op.source,$op.temp,$false)
        if((Get-FileDigest $op.temp) -ne $op.after){throw 'Copy verification failed.'}
    }
}
if(!$Restore){
    $receipt=@{year=$year;files=@($plan | ForEach-Object {@{path=$_.path;before=$_.before;after=$_.after}})}
    $receipt | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $backup 'receipt.json') -Encoding UTF8
}
$done=@()
try{
    foreach($op in $plan){
        Assert-GameClosed
        if((Read-Current (Get-Target $op.path)) -ne $op.before){throw 'File changed while patching.'}
        if(!$op.after){
            [IO.File]::Move($op.target,$op.temp)
        }elseif(!$op.before){
            [IO.Directory]::CreateDirectory((Split-Path -Parent $op.target)) | Out-Null
            [IO.File]::Move($op.temp,$op.target)
        }else{
            [IO.File]::Replace($op.temp,$op.target,[NullString]::Value)
        }
        $done+=$op
        if((Read-Current $op.target) -ne $op.after){throw 'Installed file verification failed.'}
    }
}catch{
    foreach($op in $done){
        if((Read-Current $op.target) -ne $op.after){continue}
        if($op.before){[IO.File]::Copy($op.saved,$op.target,$true)}
        else{[IO.File]::Move($op.target,$op.temp)}
    }
    throw
}
if($Restore){Write-Output "Restored FL$year files from the patch backup."}
else{Write-Output "Updated FL$year. Keep the backup path for Restore.cmd."}

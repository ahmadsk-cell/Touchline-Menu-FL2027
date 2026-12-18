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
function Set-LightingModule([string]$From,[string]$Before,[string]$After){
    $tmp=Join-Path $modules ("TouchlineLight-"+[guid]::NewGuid().ToString('N')+'.tmp')
    try {
        [IO.File]::Copy($From,$tmp,$false)
        if((Get-FileDigest $tmp) -ne $After){throw 'Copy verification failed.'}
        Assert-GameClosed
        if((Get-FileDigest $target) -ne $Before){throw 'Lighting module changed during this operation.'}
        [IO.File]::Replace($tmp,$target,[NullString]::Value)
        if((Get-FileDigest $target) -ne $After){throw 'Installed file verification failed.'}
    } finally {
        if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}
    }
}
Write-Host 'Touchline Menu v3.2.0 | Menu-only badge lighting | FL26 and FL27'
Assert-GameClosed
if(!$SiderDir){$SiderDir=Read-Host 'Full path to SiderAddons'}
$root=Resolve-PatchPath $SiderDir
$ini=Join-Path $root 'sider.ini'
if(!(Test-Path -LiteralPath $ini -PathType Leaf)){throw 'Select the SiderAddons folder containing sider.ini.'}
$modules=Join-Path $root 'modules'
$target=Join-Path $modules 'TouchlineLight.lua'
$base=Join-Path $root 'TouchlineMenu-backups'
$old=@{'26'='288714a8b6dbc85bdd8ab867eacdff3a6deff1bb47707ad7e1c54ab4b1e545ed';'27'='c26664982157bf9013315801a7ce99ba7f846d3fa32c916467213b99069d460d'}
$new=@{'26'='6113fae210eda7d809a2a32b963b11d02466610977065934aee87eacdfad93bb';'27'='a09d9cbe4a494fa3c5bdd939ac2f58cfab3527f31009b7b275fecc016102a2bd'}
if(!$Restore -and !([IO.File]::ReadAllText($ini) -match '(?im)^\s*lua\.module\s*=\s*"(?:\.[\\/])?TouchlineLight\.lua"')){
    Write-Output 'Badge lighting is disabled or not installed. No patch needed. No settings changed.'
    return
}
Assert-LocalItem $modules
Assert-LocalItem $target
$hash=Get-FileDigest $target
$year=if($hash -in @($old['26'],$new['26'])){'26'}elseif($hash -in @($old['27'],$new['27'])){'27'}else{throw 'Unrecognised or modified lighting module. Use the full v3.2.0 installer instead.'}
$game=Join-Path (Split-Path -Parent $root) "FL_20$year.exe"
if(!(Test-Path -LiteralPath $game -PathType Leaf)){throw "FL$year lighting module and game folder do not match."}
if(Test-Path -LiteralPath $base){Assert-LocalItem $base}
if($Restore){
    if($hash -eq $old[$year]){Write-Output 'Original lighting is already installed.';return}
    if(!$BackupDirectory){$BackupDirectory=Read-Host 'Full backup folder printed by Patch.cmd'}
    $backup=Resolve-PatchPath $BackupDirectory
    if((Split-Path -Parent $backup) -ne $base -or (Split-Path -Leaf $backup) -notmatch '^MenuOnlyLight-\d{8}-\d{6}-\d{3,6}$'){throw 'Choose the matching lighting patch backup under TouchlineMenu-backups.'}
    $saved=Join-Path $backup 'files\modules\TouchlineLight.lua'
    if((Get-FileDigest $saved) -ne $old[$year]){throw 'Original module verification failed.'}
    Set-LightingModule $saved $new[$year] $old[$year]
    Write-Output "Restored original FL$year lighting. Restart Sider and Football Life."
    return
}
if($hash -eq $new[$year]){Write-Output 'Menu-only lighting is already installed.';return}
if((Get-FileDigest (Join-Path $modules 'TouchlineLight.dll')) -ne '97e37c6822d114576f982f6e53943b209f8dfc38440cc70a4901930d5cb0fb20'){
    throw 'A different lighting DLL was detected. Use the matching full v3.2.0 installer.'
}
$source=Join-Path $PSScriptRoot "FL$year\TouchlineLight.lua"
if((Get-FileDigest $source) -ne $new[$year]){throw 'Patch checksum failed. Extract a fresh copy of the ZIP.'}
$backup=Join-Path $base ('MenuOnlyLight-'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
if(Test-Path -LiteralPath $backup){throw 'A backup already exists. Retry in a moment.'}
$saved=Join-Path $backup 'files\modules\TouchlineLight.lua'
[IO.Directory]::CreateDirectory((Split-Path -Parent $saved)) | Out-Null
[IO.File]::Copy($target,$saved,$false)
if((Get-FileDigest $saved) -ne $hash){throw 'Could not verify backup. No changes made.'}
Write-Output "Backup: $backup"
Set-LightingModule $source $hash $new[$year]
Write-Output "Updated FL$year badge lighting. Restart Sider and Football Life."

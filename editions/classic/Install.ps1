param([Parameter(Mandatory=$true)][string]$SiderDir,[switch]$SkipPalette)
. (Join-Path $PSScriptRoot 'scripts\Common.ps1')
. (Join-Path $PSScriptRoot 'scripts\Check-FL2027.ps1')
$root=[IO.Path]::GetFullPath($SiderDir)
$iniPath=Get-ContainedPath $root 'sider.ini'
if(!(Test-Path -LiteralPath $iniPath -PathType Leaf)){throw 'Select the SiderAddons folder containing sider.ini.'}
Test-FL2027Executable (Join-Path (Split-Path -Parent $root) 'FL_2027.exe')
$encoding=[Text.Encoding]::GetEncoding(28591)
$ini=$encoding.GetString([IO.File]::ReadAllBytes($iniPath))
foreach($setting in @('livecpk','lua')){
    if($ini -match ('(?mi)^[ \t]*'+$setting+'\.enabled[ \t]*=[ \t]*0(?:[ \t;]|$)')){throw "Enable $setting in sider.ini before installing."}
}
$manifest=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'manifest.json') -Raw | ConvertFrom-Json
$classic = $manifest.edition -eq 'classic'
$modulePayload=@(
    'modules/TouchlineMenuColors.lua',
    'modules/TouchlineClassicLauncher.lua',
    'modules/TouchlineClassicML.bin',
    'modules/TouchlineClassicBAL.bin',
    'content/touchline-menu/classic-10.str',
    'content/touchline-menu/classic-11.str',
    'content/touchline-menu/classic-12.str',
    'modules/TouchlineMLDashboard.lua',
    'modules/TouchlineMLDashboard/MLMainManu.json',
    'modules/TouchlineMLDashboard/MLRestoreBackground.json',
    'modules/TouchlineMLDashboard/RankingReturn.json',
    'modules/TouchlineMLDashboard/modeMainMenuFl.bin',
    'modules/TouchlineMLDashboard/modeMainMenuBAL.bin'
)
$changes=@();$seen=@{}
# Validate the entire payload before changing anything in the target game.
foreach($item in $manifest.files){
    if($seen.ContainsKey($item.path)){throw 'Duplicate manifest path'};$seen[$item.path]=$true
    if($item.path -notmatch '^livecpk/TouchlinePrologue2/' -and $item.path -notin $modulePayload -and
        $item.path -notin @('content/touchline-menu/map_exe.txt','content/touchline-menu/ui_bin_colors.ini')){throw 'Unexpected payload path'}
    $source=Get-ContainedPath $PSScriptRoot $item.path
    $target=Get-ContainedPath $root $item.path
    if(!(Test-Path -LiteralPath $source -PathType Leaf) -or (Get-Sha $source) -ne $item.sha256){throw "Package checksum failed: $($item.path)"}
    $changes+=@{path=$item.path;source=$source;after=$item.sha256;before=$(if(Test-Path -LiteralPath $target){Get-Sha $target}else{$null})}
}
# Earlier development builds installed this obsolete override. Remove only a
# known development copy; never remove an independently modified file.
foreach($item in $manifest.retired){
    $target=Get-ContainedPath $root $item.path
    if(Test-Path -LiteralPath $target){
        $hash=Get-Sha $target
        if($item.known_sha256 -notcontains $hash){throw "An independently edited obsolete override exists: $($item.path). Move it aside before installing."}
        $changes+=@{path=$item.path;source=$null;after=$null;before=$hash}
    }
}
$newline=if($ini.Contains("`r`n")){"`r`n"}else{"`n"}
$clean=[regex]::Replace($ini,'(?mi)^[ \t]*cpk\.root[ \t]*=[ \t]*"\.\\livecpk\\TouchlinePrologue2"[^\r\n]*(\r?\n|$)','')
$clean=[regex]::Replace($clean,'(?mi)^[ \t]*lua\.module[ \t]*=[ \t]*"(?:\.\\)?(?:TouchlineMenuColors|TouchlineMLDashboard|MLMenuLayoutTrial|TouchlineClassicLauncher|TouchlineLauncher)\.lua"[^\r\n]*(\r?\n|$)','')
# All required assets now live in the Touchline root. Disable the former
# fallback packs and duplicate palette runtime, keeping their files on disk.
$legacyRoots='(?mi)^[ \t]*cpk\.root[ \t]*=[ \t]*"\.\\livecpk\\(?:MenuC1987|UIColors|TouchlinePrologue)"[^\r\n]*'
$clean=[regex]::Replace($clean,$legacyRoots,'; Disabled by Touchline standalone: $0')
if(!$SkipPalette){$clean=[regex]::Replace($clean,'(?mi)^[ \t]*lua\.module[ \t]*=[ \t]*"UIColors\.lua"[^\r\n]*','; Disabled by Touchline standalone: $0')}
# The stock FL 2027 switcher writes green into four entries of this same
# palette after startup. Keep the theme as the single owner of those colors.
if(!$SkipPalette){$clean=[regex]::Replace($clean,'(?mi)^[ \t]*lua\.module[ \t]*=[ \t]*"switcher[\\/]SPcolor\.lua"[^\r\n]*','; Disabled by Touchline FL 2027 palette: $0')}
$section=[regex]::Match($clean,'(?mi)^[ \t]*\[sider\][^\r\n]*(?:\r?\n|$)')
if(!$section.Success){throw 'Missing [sider] section in sider.ini.'}
$bodyStart=$section.Index+$section.Length
$nextSection=[regex]::Match($clean.Substring($bodyStart),'(?m)^[ \t]*\[')
$bodyLength=if($nextSection.Success){$nextSection.Index}else{$clean.Length-$bodyStart}
$body=$clean.Substring($bodyStart,$bodyLength)
$body=[regex]::Replace($body,'(?mi)^[ \t]*luajit\.ext\.enabled[ \t]*=[^\r\n]*(\r?\n|$)','')
$careerModule = if ($classic) { 'TouchlineClassicLauncher.lua' } else { 'TouchlineMLDashboard.lua' }
$entries=@(
    'cpk.root = ".\livecpk\TouchlinePrologue2"'
    'luajit.ext.enabled = 1'
    ('lua.module = "' + $careerModule + '"')
    if(!$SkipPalette){'lua.module = "TouchlineMenuColors.lua"'}
) -join $newline
$prefix=if($section.Value -match '\n$'){''}else{$newline}
$updated=$clean.Substring(0,$bodyStart)+$prefix+$entries+$newline+$body+$clean.Substring($bodyStart+$bodyLength)
$backup=Get-ContainedPath $root ('TouchlineMenu-backups\'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
try {
    New-Item -ItemType Directory -Path $backup | Out-Null
} catch {
    $message = "Could not create the backup folder '$backup'. " +
        'Installation stopped before writing menu files or Sider settings. ' +
        'Check that SiderAddons is writable and that TouchlineMenu-backups is a folder if it already exists. ' +
        'For a game installed under Desktop or OneDrive, check Windows Security > Protection history for blocked writes.'
    throw "$message $($_.Exception.Message)"
}
$newIni=Join-Path $backup 'sider.ini.installed'
[IO.File]::WriteAllBytes($newIni,$encoding.GetBytes($updated))
$changes+=@{path='sider.ini';source=$newIni;after=(Get-Sha $newIni);before=(Get-Sha $iniPath)}
$receipt=@{schema=1;version=$manifest.version;status='prepared';files=@($changes | ForEach-Object {@{path=$_.path;before=$_.before;after=$_.after}})}
$receiptPath=Join-Path $backup 'receipt.json'
# Finish and verify every backup before installing or retiring any file.
foreach($change in $changes){
    if($null -ne $change.before){Copy-Checked (Get-ContainedPath $root $change.path) (Get-ContainedPath (Join-Path $backup 'files') $change.path) $change.before}
}
$receipt | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $receiptPath -Encoding UTF8
try {
    foreach($change in $changes){
        $target=Get-ContainedPath $root $change.path
        if($null -ne $change.after){Copy-Checked $change.source $target $change.after}
        elseif(Test-Path -LiteralPath $target){Remove-Item -LiteralPath $target}
    }
    $receipt.status='installed'
    $receipt | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $receiptPath -Encoding UTF8
} catch {
    foreach($change in $changes){
        $target=Get-ContainedPath $root $change.path
        if($null -ne $change.before){Copy-Checked (Get-ContainedPath (Join-Path $backup 'files') $change.path) $target $change.before}
        elseif(Test-Path -LiteralPath $target){Remove-Item -LiteralPath $target}
    }
    $receipt.status='rolled-back';$receipt | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $receiptPath -Encoding UTF8
    throw
}
Write-Output "Installed Touchline Menu $($manifest.version). Restart Sider and Football Life."
Write-Output "Backup: $backup"

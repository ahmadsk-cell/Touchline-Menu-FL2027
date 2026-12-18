param([switch]$SkipGlow,[switch]$SkipPalette,[switch]$Restore)
$ErrorActionPreference='Stop'
Write-Host 'Touchline Menu 3.2.0 for SP Football Life 2027'
Write-Host 'Close Football Life and Sider before you continue.'
$dir=(Read-Host 'Full path to SiderAddons').Trim().Trim('"').TrimEnd('\','/')
if(!$dir){throw 'No SiderAddons path supplied.'}
if($Restore){
    $backup=(Read-Host 'Full backup folder path printed by the installer').Trim().Trim('"').TrimEnd('\','/')
    if(!$backup){throw 'No backup selected.'}
    & (Join-Path $PSScriptRoot 'Uninstall.ps1') -SiderDir $dir -BackupDirectory $backup
}else{
    & (Join-Path $PSScriptRoot 'Install.ps1') -SiderDir $dir -SkipGlow:$SkipGlow -SkipPalette:$SkipPalette
}

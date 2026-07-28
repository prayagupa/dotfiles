[CmdletBinding()]
param(
    [string]$ProfileName = "",
    [ValidateNotNullOrEmpty()]
    [string]$ColorScheme = "Solarized Light",
    [string]$SettingsPath = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $SettingsPath -PathType Leaf)) {
    throw "Windows Terminal settings not found: $SettingsPath"
}

$config = Get-Content -Raw -LiteralPath $SettingsPath | ConvertFrom-Json
$profiles = @($config.profiles.list)

if ($ProfileName) {
    $matches = @($profiles | Where-Object { $_.name -eq $ProfileName })
} else {
    $matches = @($profiles | Where-Object {
        $_.guid -eq $config.defaultProfile -and $_.source -eq "Microsoft.WSL"
    })

    if ($matches.Count -eq 0) {
        $matches = @($profiles | Where-Object {
            $_.source -eq "Microsoft.WSL" -and -not $_.hidden
        })
    }
}

if ($matches.Count -ne 1) {
    $available = @($profiles | Where-Object { $_.source -eq "Microsoft.WSL" } | ForEach-Object { $_.name }) -join ", "
    throw "Expected one Windows Terminal WSL profile, found $($matches.Count). Set WINDOWS_TERMINAL_PROFILE to one of: $available"
}

$profile = $matches[0]
$property = $profile.PSObject.Properties["colorScheme"]

if ($property -and $property.Value -eq $ColorScheme) {
    Write-Output "[dotfiles] Windows Terminal profile '$($profile.name)' already uses '$ColorScheme'"
    exit 0
}

if ($property) {
    $property.Value = $ColorScheme
} else {
    $profile | Add-Member -NotePropertyName colorScheme -NotePropertyValue $ColorScheme
}

$timestamp = Get-Date -Format "yyyyMMddTHHmmss"
$backupPath = "$SettingsPath.dotfiles-backup-$timestamp-$PID"
$temporaryPath = "$SettingsPath.dotfiles-$PID.tmp"
$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)

Copy-Item -LiteralPath $SettingsPath -Destination $backupPath
try {
    $json = $config | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($temporaryPath, "$json$([Environment]::NewLine)", $utf8WithoutBom)
    Move-Item -LiteralPath $temporaryPath -Destination $SettingsPath -Force
} finally {
    if (Test-Path -LiteralPath $temporaryPath) {
        Remove-Item -LiteralPath $temporaryPath -Force
    }
}

Write-Output "[dotfiles] Windows Terminal profile '$($profile.name)' now uses '$ColorScheme'"
Write-Output "[dotfiles] backup: $backupPath"
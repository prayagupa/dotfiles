$ErrorActionPreference = "Stop"

$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) "windows-terminal.ps1"
$testDirectory = Join-Path $env:TEMP "dotfiles-windows-terminal-$([guid]::NewGuid())"
$settingsPath = Join-Path $testDirectory "settings.json"

New-Item -ItemType Directory -Path $testDirectory | Out-Null

try {
    $fixture = [ordered]@{
        defaultProfile = "{wsl-guid}"
        copyOnSelect = $false
        profiles = [ordered]@{
            defaults = [pscustomobject]@{}
            list = @(
                [ordered]@{
                    guid = "{powershell-guid}"
                    hidden = $false
                    name = "PowerShell"
                },
                [ordered]@{
                    guid = "{wsl-guid}"
                    hidden = $false
                    name = "Ubuntu-Test"
                    source = "Microsoft.WSL"
                }
            )
        }
        schemes = @()
    }

    $fixture | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $settingsPath -Encoding UTF8

    & $scriptPath -SettingsPath $settingsPath
    $updated = Get-Content -Raw -LiteralPath $settingsPath | ConvertFrom-Json
    $ubuntu = $updated.profiles.list | Where-Object { $_.name -eq "Ubuntu-Test" }

    if ($ubuntu.colorScheme -ne "Solarized Light") {
        throw "Solarized Light was not applied"
    }
    if ($updated.copyOnSelect -ne $false) {
        throw "An unrelated setting changed"
    }
    if (@(Get-ChildItem -LiteralPath $testDirectory -Filter "settings.json.dotfiles-backup-*").Count -ne 1) {
        throw "Expected exactly one backup"
    }

    & $scriptPath -SettingsPath $settingsPath
    if (@(Get-ChildItem -LiteralPath $testDirectory -Filter "settings.json.dotfiles-backup-*").Count -ne 1) {
        throw "The idempotent run created another backup"
    }

    Write-Output "Windows Terminal test: passed"
} finally {
    Remove-Item -LiteralPath $testDirectory -Recurse -Force
}
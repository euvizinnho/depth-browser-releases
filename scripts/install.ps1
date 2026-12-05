# Depth Browser - downloads, verifies and installs the latest version.
#
# Usage:
#   irm https://raw.githubusercontent.com/euvizinnho/depth-browser-releases/main/scripts/install.ps1 | iex
#
# ASCII only on purpose: the script runs through "iex" from text downloaded over
# the network, and PowerShell 5.1 (the default on Windows) does not always detect
# UTF-8 on that path, so special characters can break the parser on some locales.
#
# What it does, in order: asks GitHub for the latest release, downloads the
# installer to the temp folder, checks its SHA-512 hash against the one published
# by the build (latest.yml) and only then opens it. If the hash does not match,
# the file is deleted and nothing is run.

$ErrorActionPreference = 'Stop'
$repo = 'euvizinnho/depth-browser-releases'

Write-Host ''
Write-Host '  Depth Browser - installer' -ForegroundColor Cyan
Write-Host ''

Write-Host 'Looking up the latest version...'
$release = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -Headers @{ 'User-Agent' = 'depth-browser-installer' }

$asset = $release.assets | Where-Object { $_.name -like '*.exe' } | Select-Object -First 1
if (-not $asset) {
    throw "Installer not found in release $($release.tag_name)."
}

$ymlAsset = $release.assets | Where-Object { $_.name -eq 'latest.yml' } | Select-Object -First 1

Write-Host ("Version: {0}  ({1} MB)" -f $release.tag_name, [math]::Round($asset.size / 1MB))
Write-Host "Downloading $($asset.name)..."

$target = Join-Path $env:TEMP $asset.name
Invoke-WebRequest $asset.browser_download_url -OutFile $target

if ($ymlAsset) {
    Write-Host 'Checking integrity (SHA-512)...'

    # GitHub serves latest.yml as application/octet-stream, so PowerShell 5.1
    # returns bytes instead of text. Without this the regex below never matches.
    $ymlResposta = Invoke-WebRequest $ymlAsset.browser_download_url -UseBasicParsing
    if ($ymlResposta.Content -is [byte[]]) {
        $ymlTexto = [System.Text.Encoding]::UTF8.GetString($ymlResposta.Content)
    } else {
        $ymlTexto = $ymlResposta.Content
    }

    # The first unindented "sha512:" in the file. The one under "files:" has the
    # same value, indented.
    if ($ymlTexto -match '(?m)^sha512:\s*(\S+)') {
        $esperado = $Matches[1]
        $bytes = [System.IO.File]::ReadAllBytes($target)
        $real = [Convert]::ToBase64String([System.Security.Cryptography.SHA512]::Create().ComputeHash($bytes))

        if ($real -ne $esperado) {
            Remove-Item $target -Force
            throw 'The hash does not match the published one. The downloaded file was deleted for safety. Try again and, if it keeps happening, report it in Issues.'
        }
        Write-Host 'OK - the file is exactly what the build produced.' -ForegroundColor Green
    } else {
        Write-Host 'Warning: could not read the hash from latest.yml. Continuing anyway.' -ForegroundColor Yellow
    }
} else {
    Write-Host 'Warning: this release has no latest.yml. Continuing without a hash check.' -ForegroundColor Yellow
}

Write-Host 'Opening the installer. SmartScreen should warn that the app is not digitally signed (see README): click "More info", then "Run anyway".'
Start-Process $target

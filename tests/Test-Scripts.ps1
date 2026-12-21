#requires -Version 5.1
# Windows-only validation; no downloads or yt-dlp installation needed.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
foreach ($name in 'Get-Subtitles.ps1', 'Subtitle-Downloader-GUI.ps1', 'Invoke-SubtitleTask.ps1', 'tests/Test-Worker.ps1') {
    $tokens = $null
    $errors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $root $name), [ref]$tokens, [ref]$errors)
    if ($errors.Count -gt 0) {
        $errors | ForEach-Object { Write-Host "$name : $($_.Message)" }
        throw "Syntax errors in $name"
    }
    Write-Host "Parsed $name"
}
$gui = Join-Path $root 'Subtitle-Downloader-GUI.ps1'
& powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File $gui -SmokeTest
if ($LASTEXITCODE -ne 0) { throw 'GUI smoke test failed.' }
& (Join-Path $PSScriptRoot 'Test-Worker.ps1')
Write-Host 'WINDOWS SCRIPT CHECKS PASSED'

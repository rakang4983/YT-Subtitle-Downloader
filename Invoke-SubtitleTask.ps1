#requires -Version 5.1
<#
.SYNOPSIS
Internal Windows GUI worker. Executes the existing downloader with data read
from a private temporary task file and records the exit code as plain text.
#>
[CmdletBinding()]
param([Parameter(Mandatory = $true)][string]$TaskFile)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Console]::OutputEncoding

$code = 1
$resultFile = Join-Path ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($TaskFile))) 'exit-code.txt'
try {
    $data = [IO.File]::ReadAllText($TaskFile) | ConvertFrom-Json
    $allowed = @('Url','Languages','AllVideos','ManualOnly','Srt','OutputFolder','ListLanguages','SelfTest')
    $parameters = @{}
    foreach ($property in $data.PSObject.Properties) {
        if ($property.Name -notin $allowed) { throw "Unknown task parameter: $($property.Name)" }
        $parameters[$property.Name] = $property.Value
    }
    $parameters.PlainLog = $true
    $backend = Join-Path $PSScriptRoot 'Get-Subtitles.ps1'
    $global:LASTEXITCODE = 0
    & $backend @parameters
    $code = [int]$LASTEXITCODE
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    $code = 1
}
try {
    [IO.File]::WriteAllText($resultFile, $code.ToString([Globalization.CultureInfo]::InvariantCulture), [Text.UTF8Encoding]::new($false))
} catch {
    [Console]::Error.WriteLine("Unable to record task status: " + $_.Exception.Message)
    if ($code -eq 0) { $code = 1 }
}
exit $code

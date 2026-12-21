#requires -Version 5.1
# Regression test for the v0.3 GUI's misleading exit status and XML logs.
# Uses a temporary fake backend, not YouTube, yt-dlp or FFmpeg.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$temp = Join-Path ([IO.Path]::GetTempPath()) ('yt gui test ' + [Guid]::NewGuid().ToString('N'))
$null = [IO.Directory]::CreateDirectory($temp)
try {
    $worker = Join-Path $temp 'Invoke-SubtitleTask.ps1'
    Copy-Item -LiteralPath (Join-Path $root 'Invoke-SubtitleTask.ps1') -Destination $worker
    @'
param([string]$Url, [switch]$PlainLog)
if (-not $PlainLog) { throw 'Plain-log mode missing.' }
Write-Output 'Plain activity log'
switch ($Url) {
    'success' { exit 0 }
    'failure' { [Console]::Error.WriteLine('Simulated downloader error'); exit 7 }
    'exception' { throw 'Simulated exception' }
    default { throw 'Unexpected test task' }
}
'@ | Set-Content -LiteralPath (Join-Path $temp 'Get-Subtitles.ps1') -Encoding ASCII

    $exe = (Get-Command -Name powershell.exe -CommandType Application | Select-Object -First 1).Source
    foreach ($case in @(
        @{ scenario = 'success'; code = 0; errorText = '' },
        @{ scenario = 'failure'; code = 7; errorText = 'Simulated downloader error' },
        @{ scenario = 'exception'; code = 1; errorText = 'Simulated exception' }
    )) {
        $folder = Join-Path $temp $case.scenario
        $null = [IO.Directory]::CreateDirectory($folder)
        $task = Join-Path $folder 'task.json'
        $result = Join-Path $folder 'exit-code.txt'
        $stdout = Join-Path $folder 'stdout.log'
        $stderr = Join-Path $folder 'stderr.log'
        @{ Url = $case.scenario } | ConvertTo-Json -Compress | Set-Content -LiteralPath $task -Encoding UTF8
        $arguments = @('-NoProfile','-NonInteractive','-OutputFormat','Text','-ExecutionPolicy','RemoteSigned','-File',('"' + $worker + '"'),'-TaskFile',('"' + $task + '"'))
        $process = Start-Process -FilePath $exe -ArgumentList $arguments -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
        try {
            try { $null = $process.Handle } catch { }
            if (-not $process.WaitForExit(30000)) {
                $process.Kill()
                throw "Worker timed out: $($case.scenario)"
            }
            $process.WaitForExit()
            if (-not (Test-Path -LiteralPath $result -PathType Leaf)) { throw 'Missing exit-code.txt' }
            $code = [int]([IO.File]::ReadAllText($result).Trim())
            if ($code -ne $case.code) { throw "Wrong status: $code instead of $($case.code)" }
            $out = [IO.File]::ReadAllText($stdout)
            $err = [IO.File]::ReadAllText($stderr)
            if ($out -notmatch 'Plain activity log') { throw 'Missing expected plain stdout' }
            if ($case.errorText -and $err -notlike "*$($case.errorText)*") { throw 'Missing expected stderr' }
            if (($out + $err) -match '#< CLIXML|<Objs Version=') { throw 'Unexpected raw PowerShell CLIXML' }
            Write-Host "Passed worker regression: $($case.scenario) (exit $code)"
        } finally {
            $process.Dispose()
        }
    }
} finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}

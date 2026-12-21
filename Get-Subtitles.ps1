#requires -Version 5.1
<#
.SYNOPSIS
Save available YouTube captions using yt-dlp. No audio or video is saved.
.DESCRIPTION
Paste a YouTube link when prompted. The default checks one video and
requests Hindi and English captions, including automatic tracks.
Use only with content you have permission to download.
.EXAMPLE
.\Get-Subtitles.ps1 -SelfTest
.EXAMPLE
.\Get-Subtitles.ps1
.EXAMPLE
.\Get-Subtitles.ps1 -AllVideos -Languages 'hi,en' -Srt
.EXAMPLE
.\Get-Subtitles.ps1 -ListLanguages
.EXAMPLE
.\Get-Subtitles.ps1 -Languages en -Srt -OutputFolder 'C:\Captions'
#>
[CmdletBinding(DefaultParameterSetName = 'Download')]
param(
    [Parameter(ParameterSetName = 'Test', Mandatory = $true)]
    [switch]$SelfTest,

    [Parameter(ParameterSetName = 'Download', Position = 0)]
    [Parameter(ParameterSetName = 'List', Position = 0)]
    [string]$Url,

    [Parameter(ParameterSetName = 'Download')]
    [string[]]$Languages = @('hi', 'en'),

    [Parameter(ParameterSetName = 'Download')]
    [switch]$AllVideos,

    [Parameter(ParameterSetName = 'Download')]
    [switch]$ManualOnly,

    [Parameter(ParameterSetName = 'Download')]
    [switch]$Srt,

    [Parameter(ParameterSetName = 'Download')]
    [string]$OutputFolder = (Join-Path $HOME 'YT-Subtitles'),

    [Parameter(ParameterSetName = 'List', Mandatory = $true)]
    [switch]$ListLanguages,

    [Parameter(DontShow = $true)]
    [switch]$PlainLog
)

$ErrorActionPreference = 'Stop'
# Handle native program exit codes here even in PowerShell 7 with strict native errors.
$PSNativeCommandUseErrorActionPreference = $false

# Keep human-readable GUI output on the success stream, avoiding PSHOST XML.
if ($PlainLog) { $ProgressPreference = 'SilentlyContinue' }
function Write-Status([string]$Message, [ConsoleColor]$ForegroundColor = 'Gray') {
    if ($PlainLog) { Write-Output $Message }
    else { Write-Host $Message -ForegroundColor $ForegroundColor }
}
function Write-StatusWarning([string]$Message) {
    if ($PlainLog) { Write-Output "WARNING: $Message" }
    else { Write-Warning $Message }
}

# Use the actual executable on PATH and pass the URL as a single argument.
$downloader = Get-Command -Name 'yt-dlp' -CommandType Application -ErrorAction SilentlyContinue |
    Select-Object -First 1
if (-not $downloader) {
    throw 'Install yt-dlp first. See USAGE.md, then reopen PowerShell.'
}
if (($Srt -or $SelfTest) -and -not (Get-Command -Name 'ffmpeg' -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'SRT conversion needs FFmpeg. Install it or run without -Srt to save VTT.'
}
# Keep the offline check and online runs independent of system yt-dlp settings.
$baseOptions = @(
    '--ignore-config', '--no-plugin-dirs', '--skip-download',
    '--abort-on-error', '--retries', '0', '--fragment-retries', '0',
    '--extractor-retries', '0', '--no-progress', '--windows-filenames'
)

if ($SelfTest) {
    # Exercise yt-dlp's actual subtitle writer and FFmpeg with an in-memory cue.
    # No video link, account, cookies or network connection is needed.
    Write-Status 'Checking local tools. No YouTube requests.'
    $version = & $downloader.Source --ignore-config --no-plugin-dirs --version
    if ($LASTEXITCODE -ne 0) { throw 'Could not read the yt-dlp version.' }
    Write-Status "yt-dlp $version"
    $runtime = Get-Command -Name 'deno' -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($runtime) {
        $denoInfo = & $runtime.Source --version
        if ($LASTEXITCODE -eq 0) { Write-Status (@($denoInfo)[0]) }
        else { Write-StatusWarning 'Deno could not start. YouTube may need it.' }
    } else {
        Write-StatusWarning 'Deno was not found on PATH. YouTube may need it.'
    }
    $sample = @{
        id = 'local-test'
        title = 'Offline subtitle test'
        ext = 'mp4'
        extractor = 'local'
        extractor_key = 'Local'
        url = 'data:video/mp4;base64,AA=='
        subtitles = @{
            en = @(@{
                ext = 'vtt'
                data = "WEBVTT`n`n00:00:01.000 --> 00:00:04.000`nSubtitle test OK`n`n"
            })
        }
    } | ConvertTo-Json -Depth 6 -Compress
    $testFolder = Join-Path ([IO.Path]::GetTempPath()) ('yt-subs-' + [Guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($testFolder)
    try {
        $testOptions = $baseOptions + @(
            '--quiet', '--write-subs', '--sub-langs', 'en', '--convert-subs', 'srt',
            '--paths', $testFolder, '--output', 'check.%(ext)s', '--load-info-json', '-'
        )
        $sample | & $downloader.Source @testOptions
        $sampleFile = Join-Path $testFolder 'check.en.srt'
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $sampleFile -PathType Leaf)) {
            throw 'Local conversion failed. Check the yt-dlp and FFmpeg messages above.'
        }
        $text = [IO.File]::ReadAllText($sampleFile)
        if (-not $text.Contains('00:00:01,000 --> 00:00:04,000') -or -not $text.Contains('Subtitle test OK')) {
            throw 'The sample SRT failed its timestamp or text check.'
        }
        Write-Status 'OFFLINE TEST PASSED' -ForegroundColor Green
        Write-Status 'yt-dlp and FFmpeg created a valid sample SRT. YouTube access was not tested.'
    } finally {
        Remove-Item -LiteralPath $testFolder -Recurse -Force -ErrorAction SilentlyContinue
    }
    return
}

if ([string]::IsNullOrWhiteSpace($Url)) {
    $Url = Read-Host 'Paste a YouTube video, playlist or channel link, then press Enter'
}
$Url = $Url.Trim()
$parsed = $null
if (-not [Uri]::TryCreate($Url, [UriKind]::Absolute, [ref]$parsed) -or
    $parsed.Scheme -ne 'https' -or $parsed.UserInfo -or -not $parsed.IsDefaultPort -or
    $parsed.Host -notmatch '^(?:(?:www\.|m\.|music\.)?youtube\.com|youtu\.be)$' -or
    $parsed.AbsolutePath -eq '/' -or $Url -match '[\s"\\]') {
    throw 'Paste a full HTTPS link such as https://www.youtube.com/@YourChannel/videos'
}

$options = $baseOptions + @(
    '--ignore-no-formats-error', '--sleep-requests', '1', '--sleep-subtitles', '5'
)
if ($AllVideos) {
    Write-Status 'Channel or playlist mode. Press Ctrl+C to stop.'
    $options += '--lazy-playlist'
} else {
    # A shared video URL may also contain a playlist. Avoid a surprise batch.
    $options += @('--no-playlist', '--playlist-items', '1')
}

if ($ListLanguages) {
    $options += '--list-subs'
} else {
    $codes = (($Languages -join ',') -split ',') | ForEach-Object { $_.Trim() }
    $selection = $codes -join ','
    if ($selection -eq 'all') {
        $selection = 'all'
        Write-StatusWarning 'All languages may include many automatic translations. Consider -ManualOnly.'
    } elseif ($selection -notmatch '^[a-zA-Z]{2,3}(-[a-zA-Z0-9]+)*(,[a-zA-Z]{2,3}(-[a-zA-Z0-9]+)*)*$') {
        throw "Use comma-separated language codes such as 'hi,en', 'en-US', or 'all'."
    }

    # Keep downloaded files outside the project so they stay out of GitHub.
    if ([string]::IsNullOrWhiteSpace($OutputFolder)) {
        throw 'Choose a non-empty output folder.'
    }
    $folder = [IO.Path]::GetFullPath($OutputFolder)
    $null = [System.IO.Directory]::CreateDirectory($folder)
    $options += @(
        '--paths', $folder,
        '--output', '%(title).90s [%(id)s].%(ext)s',
        '--no-overwrites', '--write-subs',
        '--sub-langs', "$selection,-live_chat",
        '--sub-format', 'vtt/best'
    )
    if (-not $ManualOnly) { $options += '--write-auto-subs' }
    if ($Srt) { $options += @('--convert-subs', 'srt') }
    Write-Status "Language codes: $selection"
    Write-Status "Output folder: $folder"
}

$options += @('--', $Url)
& $downloader.Source @options
if ($LASTEXITCODE -ne 0) {
    $resultCode = $LASTEXITCODE
    Write-StatusWarning "Stopped on a yt-dlp error (exit $resultCode). For HTTP 429, pause and try later. No automatic retry."
    exit $resultCode
}
if (-not $ListLanguages) {
    Write-Status 'Finished checking. If a caption is missing, try -ListLanguages on that video.'
}

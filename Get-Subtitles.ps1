#requires -Version 5.1
<#
.SYNOPSIS
Save available YouTube captions using yt-dlp. No audio or video is saved.
.DESCRIPTION
Paste a YouTube link when prompted. The default checks one video and
requests Hindi and English captions, including automatic tracks.
Use only with content you have permission to download.
.EXAMPLE
.\Get-Subtitles.ps1
.EXAMPLE
.\Get-Subtitles.ps1 -AllVideos -Languages 'hi,en' -Srt
.EXAMPLE
.\Get-Subtitles.ps1 -ListLanguages
#>
[CmdletBinding(DefaultParameterSetName = 'Download')]
param(
    [Parameter(Position = 0)]
    [string]$Url,

    [Parameter(ParameterSetName = 'Download')]
    [string[]]$Languages = @('hi', 'en'),

    [Parameter(ParameterSetName = 'Download')]
    [switch]$AllVideos,

    [Parameter(ParameterSetName = 'Download')]
    [switch]$ManualOnly,

    [Parameter(ParameterSetName = 'Download')]
    [switch]$Srt,

    [Parameter(ParameterSetName = 'List', Mandatory = $true)]
    [switch]$ListLanguages
)

$ErrorActionPreference = 'Stop'

# Use the actual executable on PATH and pass the URL as a single argument.
$downloader = Get-Command -Name 'yt-dlp' -CommandType Application -ErrorAction SilentlyContinue |
    Select-Object -First 1
if (-not $downloader) {
    throw 'Install yt-dlp first. See USAGE.md, then reopen PowerShell.'
}
if ($Srt -and -not (Get-Command -Name 'ffmpeg' -CommandType Application -ErrorAction SilentlyContinue)) {
    throw 'SRT conversion needs FFmpeg. Install it or run without -Srt to save VTT.'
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

$options = @(
    '--ignore-config', '--no-plugin-dirs',
    '--skip-download', '--ignore-no-formats-error',
    '--sleep-requests', '1', '--sleep-subtitles', '5',
    '--no-progress', '--windows-filenames'
)
if ($AllVideos) {
    Write-Host 'Channel or playlist mode. Press Ctrl+C to stop.'
    $options += @('--lazy-playlist', '--no-abort-on-error')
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
        Write-Warning 'All languages may include many automatic translations. Consider -ManualOnly.'
    } elseif ($selection -notmatch '^[a-zA-Z]{2,3}(-[a-zA-Z0-9]+)*(,[a-zA-Z]{2,3}(-[a-zA-Z0-9]+)*)*$') {
        throw "Use comma-separated language codes such as 'hi,en', 'en-US', or 'all'."
    }

    # Keep downloaded files outside the project so they stay out of GitHub.
    $folder = Join-Path -Path $HOME -ChildPath 'YT-Subtitles'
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
    Write-Host "Language codes: $selection"
    Write-Host "Output folder: $folder"
}

$options += @('--', $Url)
& $downloader.Source @options
if ($LASTEXITCODE -ne 0) {
    throw "yt-dlp reported an error (exit $LASTEXITCODE). Check the messages above. If you see HTTP 429, stop and try later."
}
if (-not $ListLanguages) {
    Write-Host 'Finished checking. If a caption is missing, try -ListLanguages on that video.'
}

[![Windows checks](https://github.com/rakang4983/YT-Subtitle-Downloader/actions/workflows/windows-checks.yml/badge.svg)](https://github.com/rakang4983/YT-Subtitle-Downloader/actions/workflows/windows-checks.yml)

# YT Subtitle Downloader

A simple Windows desktop app and PowerShell tool for saving available YouTube captions as timestamped text. Download subtitle files from a video, playlist or channel without downloading video or audio. Useful for studying, reviewing permitted transcripts, and preparing caption files.

[Setup & troubleshooting](USAGE.md) · [Changelog](CHANGELOG.md) · [Report an issue](../../issues/new/choose)
## Application preview

![YT Subtitle Downloader Windows GUI](screenshot.png)

[Download v0.3.1 Beta](https://github.com/rakang4983/YT-Subtitle-Downloader/releases/tag/v0.3.1)

## Quick start: Windows desktop app

1. Download the project ZIP from **Releases** or **Code → Download ZIP**, and extract it.
2. Install the required tools using the [Windows setup guide](USAGE.md#1-install-the-tools-on-windows). Reopen the app afterward.
3. Review the scripts. If you trust them, unblock the downloaded ZIP before extracting it (or unblock the individual scripts in Windows file Properties).
4. Double-click **Start-GUI.cmd**. Paste a YouTube link, choose a language and format, then click **Download subtitles**.

Start with one video. Use **Check languages** to see which subtitle tracks are available and **Open folder** to find the output files. The optional **Offline self-test** checks local conversion without making YouTube requests.

## Features

| | |
|---|---|
| **Desktop GUI** | Paste a URL, choose Hindi + English, Hindi, English or custom language codes. |
| **Flexible scope** | Single video by default; choose an entire playlist or channel when needed. |
| **Caption options** | Creator-provided only or include automatic tracks; SRT or native format (VTT preferred). |
| **File management** | Choose your destination folder and open it from the app. Existing captions are not deliberately overwritten. |
| **Activity log** | Follow the current download, copy error details, stop a batch and check installed tools. |
| **PowerShell CLI** | All existing commands remain available; scripts can choose their own output directory. |

## Requirements

- Windows with Windows PowerShell 5.1 (desktop interface uses built-in WPF).
- [yt-dlp](https://github.com/yt-dlp/yt-dlp) for downloading available captions.
- [Deno](https://deno.com/runtime) for YouTube JavaScript challenge support when needed.
- [FFmpeg](https://ffmpeg.org/) for SRT conversion and the offline conversion test.

No Python GUI package or paid subscription is required. The app does not bundle yt-dlp, Deno or FFmpeg.

## PowerShell examples

Use the existing CLI if you prefer automation. Open PowerShell in the extracted folder:

```powershell
# Verify local subtitle writing and SRT conversion
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -SelfTest

# Save available creator-provided Hindi SRTs from a video
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -ManualOnly -Languages hi -Srt

# Check a video's available caption tracks
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -ListLanguages

# Save available Hindi SRTs from a channel/playlist to a custom folder
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -AllVideos -ManualOnly -Languages hi -Srt -OutputFolder "C:\Captions"
```

Paste your link when prompted. For a channel's regular uploads, copy the address of its **Videos** tab.

## Testing and limitations

The previous **v0.2** backend was tested on Windows with one video, a short playlist, a channel's regular uploads, and an offline SRT conversion. This release retains that downloader and adds the desktop interface and output folder option.

**v0.3.1 GUI validation:** A user test of v0.3 downloaded and converted a Hindi caption but exposed raw XML and a misleading error status. This patch changes the worker logging and status handling; Windows runtime confirmation of the patch is pending. The repository includes a Windows GitHub Actions workflow and a local smoke test that parse the scripts, load the interface and check task-file serialization, completion status handling and worker success/error cases without YouTube requests:

```powershell
powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File .\tests\Test-Scripts.ps1
```

The smoke test does not verify live downloads, visual layout, or cancellation on a user's machine. See [manual release verification](tests/MANUAL-TEST.md).

- Captions must already exist on YouTube. The app cannot generate speech-to-text transcripts or guarantee a caption language.
- Automatic captions can include translations and requesting every language can cause many downloads.
- HTTP 429 means requests are being limited. The downloader stops on the first download error and does not automatically retry; pause online activity and respect any retry instructions.
- Use captions only when you have permission to download them. Do not include downloaded subtitle files or sensitive logs in bug reports.

## Feedback

Try the GUI with a permitted short video first. If something fails, [open an issue](../../issues/new/choose) with your tool versions, mode, language selection and the relevant error. Remove personal paths and credentials. Feature requests and suggestions are welcome.

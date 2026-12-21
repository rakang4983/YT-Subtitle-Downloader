# YT Subtitle Downloader

[![Windows checks](https://github.com/rakang4983/YT-Subtitle-Downloader/actions/workflows/windows-checks.yml/badge.svg)](https://github.com/rakang4983/YT-Subtitle-Downloader/actions/workflows/windows-checks.yml)
[![Latest release](https://img.shields.io/github/v/release/rakang4983/YT-Subtitle-Downloader)](https://github.com/rakang4983/YT-Subtitle-Downloader/releases/latest)
[![License](https://img.shields.io/github/license/rakang4983/YT-Subtitle-Downloader)](LICENSE)

A free Windows desktop application and PowerShell tool for downloading available YouTube subtitles from videos, playlists and channels in SRT and VTT formats. Save timestamped captions without downloading video or audio.

**[Download v0.3.1 for Windows](https://github.com/rakang4983/YT-Subtitle-Downloader/releases/tag/v0.3.1)**

[Setup & troubleshooting](USAGE.md) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/rakang4983/YT-Subtitle-Downloader/issues/new)

## Application preview

![YT Subtitle Downloader Windows GUI](screenshot.png)

## Quick start

1. Open the [v0.3.1 release](https://github.com/rakang4983/YT-Subtitle-Downloader/releases/tag/v0.3.1) and download the GUI ZIP from **Assets**.
2. Review the downloaded scripts. If you trust the source, right-click the ZIP, select **Properties**, tick **Unblock** if shown, and click **Apply** before extracting it.
3. Install the required tools using the [Windows setup guide](USAGE.md#1-install-the-tools-on-windows). Restart the app after installing dependencies.
4. Extract the ZIP and double-click **Start-GUI.cmd**. No administrator privileges are required for normal use.
5. Paste a YouTube link, choose a language and format, and click **Download subtitles**.
6. Click **Open folder** to verify your downloaded subtitle files.

Start with a single video. **Check languages** lists available caption tracks, and **Offline self-test** checks local subtitle conversion without contacting YouTube.

## Features

| Feature | Description |
| --- | --- |
| Windows desktop GUI | No PowerShell commands needed for everyday downloads. |
| Flexible download scope | Save available captions from a single video, a playlist or a channel's uploads. |
| Language selection | Hindi, English, both or custom language codes. |
| Subtitle formats | SRT conversion or native caption format (VTT preferred). |
| Caption types | Include automatic captions or restrict downloads to creator-provided captions. |
| Custom output folder | Choose and open the destination folder. Existing captions are not deliberately overwritten. |
| Activity log and cancellation | Monitor tasks, copy relevant logs and stop an active batch. |
| Local diagnostics | Check dependencies and run an offline conversion test. |
| PowerShell CLI | Use the same downloader for command-line workflows and automation. |

## Requirements

- Windows with Windows PowerShell 5.1 (the desktop interface uses built-in WPF).
- [yt-dlp](https://github.com/yt-dlp/yt-dlp) for retrieving available captions.
- [Deno](https://deno.com/runtime) for YouTube JavaScript challenge support when needed.
- [FFmpeg](https://ffmpeg.org/) for SRT conversion and the offline conversion test.

The app is free and does not require Python GUI packages, a paid subscription or a separate GUI framework. yt-dlp, Deno and FFmpeg are not bundled. Follow the [installation guide](USAGE.md) to install them.

## PowerShell examples

If you prefer the command line, open PowerShell in the extracted folder:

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

## Testing

The v0.3.1 Windows GUI has been tested with the following results:

| Test | Result |
| --- | --- |
| GitHub Actions Windows script and GUI checks | Passed |
| GUI launch on Windows | Passed |
| Single-video Hindi subtitle download and SRT conversion | Passed |
| Clean activity log and completion status | Passed |
| Offline subtitle conversion self-test | Passed |
| Small playlist download and cancellation | Reported successful in local testing |

The automated workflow parses PowerShell scripts, loads the GUI, checks task-file serialization and completion status, and exercises simulated worker success and error cases without making YouTube requests.

To run the automated checks locally on Windows:

```powershell
powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File .\tests\Test-Scripts.ps1
```

These tests do not guarantee that every video, caption language or environment will work. See the [manual release verification checklist](tests/MANUAL-TEST.md) for additional testing.

## Limitations and responsible use

- Captions must already exist on YouTube. The app does not generate speech-to-text transcripts.
- Caption availability depends on the video and YouTube. Automatic captions may include translations.
- HTTP 429 indicates rate limiting. The downloader stops on the first download error and does not automatically retry. Pause online requests and respect any retry instructions.
- Download captions only when you have permission to do so. Do not upload downloaded subtitles, sensitive logs or credentials to public issues.

## Feedback and contributions

If you encounter a problem, [open an issue](https://github.com/rakang4983/YT-Subtitle-Downloader/issues/new) with your Windows version, yt-dlp version, download mode, language selection and relevant error details. Remove private URLs, personal paths and credentials before sharing logs.

Feature suggestions, bug reports and contributions are welcome. If the project is useful to you, consider giving it a star.

## License

See [LICENSE](LICENSE) for the project's license.

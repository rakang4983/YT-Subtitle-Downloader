# YT-Subtitle-Downloader

Download available subtitles from a YouTube video, playlist or channel as timestamped text files. This Windows PowerShell script uses [yt-dlp](https://github.com/yt-dlp/yt-dlp) to fetch available captions and [FFmpeg](https://ffmpeg.org/) to convert them to SRT. It skips the video and audio.

**Start with one video.** The script checks only the first item in a playlist or channel unless you add `-AllVideos`. Use it for captions you have permission to download.

[Windows setup](USAGE.md) · [Script](Get-Subtitles.ps1) · [Troubleshooting](USAGE.md#if-something-goes-wrong) · [MIT license](LICENSE)

## Quick start

1. Select **Code → Download ZIP** on GitHub and extract the ZIP.
2. Follow the [setup guide](USAGE.md) to install yt-dlp, Deno and FFmpeg. The examples use Windows PowerShell 5.1 or later.
3. Review the script. In the folder containing `Get-Subtitles.ps1`, type `powershell` in the File Explorer address bar and press Enter.

### Check your setup offline

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -SelfTest
```

Look for **OFFLINE TEST PASSED**. The script checks the text and timestamps in a sample SRT, then deletes the sample. This step makes no YouTube requests.

### Save Hindi subtitles from one video

Choose a video that has a Hindi caption track supplied by its creator. Run the command, paste the video link at the prompt and press Enter.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -ManualOnly -Languages hi -Srt
```

Press **Win + R**, enter `%USERPROFILE%\YT-Subtitles` and press Enter. Open the new `.hi.srt` file in Notepad to check the text and timestamps. The filename includes the video ID so videos with similar titles stay distinct.

### Save a playlist or a channel's regular uploads

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -AllVideos -ManualOnly -Languages hi -Srt
```

Paste a playlist link or open a channel's **Videos** tab and copy the URL ending in `/videos`. This example requests only manual Hindi captions. Videos without a matching track may produce no file. Start with a small collection and press **Ctrl+C** to stop.

## Choose the captions you want

Change the options after `Get-Subtitles.ps1` in the examples above.

| Goal | Options |
| --- | --- |
| Inspect the available languages for one video | `-ListLanguages` |
| Save manual English captions as SRT | `-ManualOnly -Languages en -Srt` |
| Include automatic captions for Hindi and English | `-Languages "hi,en" -Srt` |
| Save all manual languages, preferring VTT | `-Languages all -ManualOnly` |

Use the exact language codes shown by `-ListLanguages`. The default selection is Hindi and English, with automatic captions enabled. Without `-Srt`, yt-dlp prefers VTT and falls back to another available format.

## Version 0.2 testing and limitations

Windows tests used yt-dlp 2026.12.12 and Deno 2.9.9. The live SRT tests selected creator-provided Hindi captions with `-ManualOnly -Languages hi -Srt`.

| Test | Result |
| --- | --- |
| Offline conversion | Passed the sample SRT text and timestamp checks. |
| Single video | Saved a Hindi SRT file. |
| Short playlist | Saved Hindi SRT files for three videos. |
| Channel | Processed the channel’s Videos tab and saved available Hindi SRT files across multiple uploads. |

**Caption availability varies by video.** A channel run can finish with fewer files than videos. The test covered regular uploads with matching captions. It did not verify every language, automatic captions, Shorts or live streams.

**HTTP 429** means YouTube is limiting requests. A language can appear in the list even when its download fails. Version 0.2 stops the batch on the first download error. Pause online runs and respect any retry time the service provides. See the [yt-dlp discussion](https://github.com/yt-dlp/yt-dlp/issues/13831).

## Report a problem

Include the script version, the options you used, whether the link was for a video, playlist or channel, and the first error message. Remove personal paths, private links and credentials. You can share the results of `yt-dlp --version` and `-SelfTest` without attaching subtitle files.

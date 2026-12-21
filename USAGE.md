# YT-Subtitle-Downloader

Save available captions from a YouTube video, playlist or channel with PowerShell and [yt-dlp](https://github.com/yt-dlp/yt-dlp). No audio or video file is saved. Use links you have permission to download from.

**Version 0.3.1** fixes GUI logging and completion status. Version 0.3 added a Windows desktop GUI and an optional output folder while retaining the v0.2 offline test and stop-on-error behavior. YouTube controls access to online subtitles. This update cannot remove a server rate limit.

## 1. Install the tools on Windows

Open a regular Windows PowerShell window and run each line separately. Skip any tool you already have.

```powershell
winget install --source winget --id yt-dlp.yt-dlp -e
winget install --source winget --id DenoLand.Deno -e
```

yt-dlp retrieves captions. Deno supports YouTube's JavaScript challenges. For optional SRT conversion, also install FFmpeg if it is missing.

```powershell
winget install --source winget --id Gyan.FFmpeg -e
```

If Windows cannot find `winget`, install or update [App Installer](https://learn.microsoft.com/windows/package-manager/winget/) and reopen PowerShell.

## Launch the desktop app

1. Extract the downloaded ZIP. Review the scripts first. If you trust the download, right-click the ZIP before extraction, choose **Properties**, tick **Unblock** if shown, and extract it again. Alternatively, unblock each downloaded PowerShell script in file Properties.
2. Double-click `Start-GUI.cmd` in the extracted folder. Keep the launcher, GUI script, worker script and downloader script together.
3. Paste the YouTube link and choose **Single video / first item** or **Entire playlist or channel**. The single-video choice is the safer default.
4. Choose the language codes, creator-only option if desired, and SRT or VTT preferred. SRT requires FFmpeg.
5. Select a save folder and click **Download subtitles**. Follow the activity log, then click **Open folder** to verify the resulting files.

**Check languages** inspects the first item without downloading captions. **Offline self-test** checks whether yt-dlp and FFmpeg can create a sample subtitle locally. **Stop** cancels an active task and keeps finished files; incomplete files may remain. **Copy log** copies the visible output for troubleshooting. Review and redact personal paths and private links before sharing any log.

If a dependency is missing, follow the setup steps above and restart the application to refresh the PATH. If the launcher cannot open, run it from a command prompt to see startup errors. The GUI does not change the permanent execution policy.

## 2. Check the setup offline (PowerShell CLI)

1. Extract the ZIP. In File Explorer, open the folder containing `Get-Subtitles.ps1`.
2. Open the script in Notepad and review it before running it. If you trust it, right-click the script, choose **Properties**, tick **Unblock** if shown, and click **OK**.
3. Click File Explorer's address bar, type `powershell` and press Enter. This opens a fresh window in the right folder.
4. Run this command with FFmpeg installed. You can keep the internet disconnected for this step.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -SelfTest
```

**OFFLINE TEST PASSED** means yt-dlp wrote a local caption and FFmpeg created an SRT with the expected timestamp and text. The test checks for Deno separately, uses a temporary folder and removes its sample afterward. It does not establish whether YouTube is accepting caption requests.

## 3. Download subtitles from one video

If you just received HTTP 429, pause all online runs, including language listing. Respect any wait time the service gives you. There is no fixed reset time shown by this script.

Start with a video that has a creator-provided Hindi caption. Run this command and paste the video link when prompted. For English captions, replace `hi` with `en` if that code is listed.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -ManualOnly -Languages hi -Srt
```

The manual-only command skips auto-generated tracks. No file is expected if the requested manual language is missing. If you need to check which tracks exist, run the script with `-ListLanguages` instead. That command contacts YouTube but does not fetch the subtitle files. Check the regular subtitles section and the automatic captions section separately. If an original automatic track is listed with a code such as `en-orig`, you can request that exact code using `-Languages en-orig -Srt` without `-ManualOnly`.

For the standard Hindi and English VTT download, including automatic tracks when available, run the command below and paste one link.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1
```

The `-ExecutionPolicy RemoteSigned` option applies only to the PowerShell process that runs the script. If your organization blocks scripts, follow its policy.

**Find the result** by pressing **Win + R**, entering `%USERPROFILE%\YT-Subtitles` and pressing Enter. Open a file ending in `.srt` or `.vtt` in Notepad to check the timestamps and text. A video can have one, both or neither of those tracks. The script cannot create captions for a video that has none.

## 4. Try a channel after a successful single download

This command saves available creator-provided Hindi captions as SRT files. Paste the channel link when prompted. A channel's **Videos** tab (for example, `https://www.youtube.com/@YourChannel/videos`) targets regular uploads. A channel home link may also include Shorts and streams. A playlist link limits the batch to that playlist.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -AllVideos -ManualOnly -Languages hi -Srt
```

Use **Ctrl+C** to stop. Versions 0.2 and 0.3 stop the batch on a download error, including HTTP 429. This may leave later videos unprocessed. The script sets download, fragment and extractor retries to zero. A missing caption alone is normally skipped. A large channel can take a long time. Existing files are protected against overwriting, but running the script again still checks the links.

## Options

Add options after the script filename. Use `-SelfTest` or `-ListLanguages` by itself.

| Option | What it does |
| --- | --- |
| `-SelfTest` | Check local VTT to SRT conversion without contacting YouTube. Requires FFmpeg. |
| `-ListLanguages` | List the tracks on one video without saving them. |
| `-Languages hi` | Request Hindi only. Default codes are `hi,en`. |
| `-Languages "en-US,fr"` | Choose exact codes shown by the language list. |
| `-ManualOnly` | Skip automatic captions and translations. |
| `-Languages all -ManualOnly` | Request every available manual subtitle language except live chat. |
| `-AllVideos` | Process the channel or playlist instead of sampling one item. |
| `-Srt` | Convert the subtitles to SRT using FFmpeg. |
| `-OutputFolder "C:\Captions"` | Set a custom folder (default: `$HOME\YT-Subtitles`). |

By default the script requests manual and automatic tracks. YouTube may supply translated captions. yt-dlp prefers a manual track when the language code is identical. Requesting all automatic languages can trigger many downloads.

## If something goes wrong

- **No files**. Use `-ListLanguages` on a single video and try an exact code from the list. Check for warnings about unavailable tracks.
- **Tool not found**. Reopen PowerShell after installing and check `yt-dlp --version`, `deno --version` and, for SRT, `ffmpeg -version`.
- **HTTP 429 / Too Many Requests**. Pause online tests. If it recurs on a single manual caption, stop and check the [yt-dlp issue](https://github.com/yt-dlp/yt-dlp/issues/13831) for updates. A file path in the log alone does not prove that a file was saved.
- **A site change breaks extraction**. Update with `winget upgrade --source winget --id yt-dlp.yt-dlp -e`. Some captions may still be unavailable.
- **Reporting a bug**. Include the command, the tool versions and the error, with personal paths and private links removed. Keep cookies, tokens and downloaded captions out of the public repository.

[yt-dlp installation](https://github.com/yt-dlp/yt-dlp/wiki/Installation) • [JavaScript support](https://github.com/yt-dlp/yt-dlp/wiki/EJS) • [Subtitle options](https://github.com/yt-dlp/yt-dlp#subtitle-options) • [Deno setup](https://docs.deno.com/runtime/getting_started/installation/)

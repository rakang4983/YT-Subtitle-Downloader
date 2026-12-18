# YT-Subtitle-Downloader

Save available captions from a YouTube video, playlist or channel with PowerShell and [yt-dlp](https://github.com/yt-dlp/yt-dlp). No audio or video file is saved. Use links you have permission to download from.

**First run** • Try one video with a Hindi or English CC track. Even if you paste a channel link, the default checks just the first item.

## 1. Install the tools on Windows

Open Windows PowerShell and run each line separately. Skip any tool you already have.

```powershell
winget install --source winget --id yt-dlp.yt-dlp -e
winget install --source winget --id DenoLand.Deno -e
```

yt-dlp retrieves captions. Deno supports YouTube's JavaScript challenges. For optional SRT conversion, also install FFmpeg if it is missing.

```powershell
winget install --source winget --id Gyan.FFmpeg -e
```

If Windows cannot find `winget`, install or update [App Installer](https://learn.microsoft.com/windows/package-manager/winget/) and reopen PowerShell.

## 2. Test one video

1. Extract the ZIP. In File Explorer, open the folder containing `Get-Subtitles.ps1`.
2. Open the script in Notepad and review it before running it. If you trust it, right-click the script, choose **Properties**, tick **Unblock** if shown, and click **OK**.
3. Click File Explorer's address bar, type `powershell` and press Enter. This opens a fresh window in the right folder.
4. Run the line below, paste the video link at the prompt, then press Enter.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1
```

This setting applies only to the PowerShell process that runs the script. If your organization blocks scripts, follow its policy.

**Find the result** by pressing **Win + R**, entering `%USERPROFILE%\YT-Subtitles` and pressing Enter. Open a file ending in `.hi.vtt` or `.en.vtt` in Notepad to check the timestamps and text. A video can have one, both or neither of those tracks. The script cannot create captions for a video that has none.

## 3. Try a channel

Run this command and paste the channel link when prompted. A channel's **Videos** tab (for example, `https://www.youtube.com/@YourChannel/videos`) targets regular uploads. A channel home link may also include Shorts and streams. A playlist link limits the batch to that playlist.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\Get-Subtitles.ps1 -AllVideos
```

Use **Ctrl+C** to stop. A large channel can take a long time. Existing files are protected against overwriting, but running the script again still checks the links.

## Options

Add these at the end of the first-run command. Start a separate run for `-ListLanguages`.

| Option | What it does |
| --- | --- |
| `-ListLanguages` | List the tracks on one video without saving them. |
| `-Languages hi` | Request Hindi only. Default codes are `hi,en`. |
| `-Languages "en-US,fr"` | Choose exact codes shown by the language list. |
| `-ManualOnly` | Skip automatic captions and translations. |
| `-Languages all -ManualOnly` | Request every available manual subtitle language except live chat. |
| `-AllVideos` | Process the channel or playlist instead of sampling one item. |
| `-Srt` | Convert the subtitles to SRT using FFmpeg. |

By default the script requests manual and automatic tracks. YouTube may supply translated captions. yt-dlp prefers a manual track when the language code is identical. Requesting all automatic languages can trigger many downloads.

## If something goes wrong

- **No files**. Use `-ListLanguages` on a single video and try an exact code from the list. Check for warnings about unavailable tracks.
- **Tool not found**. Reopen PowerShell after installing and check `yt-dlp --version`, `deno --version` and, for SRT, `ffmpeg -version`.
- **HTTP 429 / Too Many Requests**. Stop the batch and try later with one video and one language. A delay between requests cannot guarantee access.
- **A site change breaks extraction**. Update with `winget upgrade --source winget --id yt-dlp.yt-dlp -e`. Some captions may still be unavailable.
- **Reporting a bug**. Include the command, the tool versions and the error, with personal paths and private links removed. Keep cookies, tokens and downloaded captions out of the public repository.

[yt-dlp installation](https://github.com/yt-dlp/yt-dlp/wiki/Installation) • [JavaScript support](https://github.com/yt-dlp/yt-dlp/wiki/EJS) • [Subtitle options](https://github.com/yt-dlp/yt-dlp#subtitle-options) • [Deno setup](https://docs.deno.com/runtime/getting_started/installation/)

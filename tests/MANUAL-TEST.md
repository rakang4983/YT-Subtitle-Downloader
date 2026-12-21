# Windows release checklist

Run on Windows after installing the tools. Test only permitted captions. Stop online requests if limited.

- [ ] Extract the ZIP into a folder with spaces in its name.
- [ ] Run `tests/Test-Scripts.ps1` with Windows PowerShell; confirm the final pass message.
- [ ] Double-click `Start-GUI.cmd`; check the interface at 100% and 150% display scaling.
- [ ] Verify the initially empty URL is rejected without starting a download.
- [ ] Paste a URL and try an invalid language code; confirm a helpful error.
- [ ] Choose a destination with spaces and an apostrophe. Use Browse and Open folder.
- [ ] Run **Offline self-test**; confirm the activity log contains OFFLINE TEST PASSED, shows a successful completion status and contains no raw CLIXML.
- [ ] Use **Check languages** on a permitted video with known caption tracks.
- [ ] Select a listed manual language and SRT, download and inspect the timestamped output file. Confirm the GUI reports finished rather than an empty exit error.
- [ ] Repeat with VTT preferred and automatic captions if allowed.
- [ ] Try a small permitted playlist, confirm the batch warning and verify captions.
- [ ] Start a permitted small batch and press Stop; confirm no worker processes persist.
- [ ] Copy the log and clear it. Confirm the UI remains responsive throughout.
- [ ] Try a missing caption language; verify the GUI does not promise a saved file.
- [ ] Close during a job and confirm the close/stop prompt works.
- [ ] Capture a real screenshot of the GUI with a non-private URL and add it to the repository README before announcing the release.

Never create a fake HTTP 429 test by repeatedly requesting subtitles.

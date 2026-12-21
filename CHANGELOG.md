# Changelog

## 0.3.1 - GUI log and completion fix

- Use a separate worker script with plain-text status messages instead of raw PowerShell host CLIXML.
- Record the worker exit code in a temporary file and use a guarded process-status fallback. Missing status is not treated as success or as a fabricated exit code.
- Added offline worker regression tests covering success, nonzero downloader exit codes and exceptions.
- User testing of v0.3 confirmed a successful Hindi subtitle conversion, but revealed incorrect GUI status and raw XML; v0.3.1 still needs Windows runtime verification.

## 0.3 - Desktop interface

- Added a native Windows WPF interface and double-click launcher.
- Added single-video / batch scope, Hindi and English presets, custom language codes, creator-only captions, SRT / VTT options, and language listing.
- Added a user-selected output folder for GUI and PowerShell users.
- Added an activity log, copy log, dependency status, offline self-test access, and cancellation.
- Preserved the v0.2 backend defaults, subtitle-only behavior, stop-on-error and zero-retry policy.
- Added Windows script parsing and GUI smoke tests, a GitHub Actions workflow, a manual release checklist, and issue-report template.

**Validation status:** Windows GUI execution and live downloads for v0.3 have not been verified. Run the included smoke test and manual checklist before publishing a stable release.

## 0.2

- Added offline SRT conversion test.
- Improved error handling and stopped batch processing on download failures.
- Documented successfully tested single-video, playlist and channel subtitle downloads.

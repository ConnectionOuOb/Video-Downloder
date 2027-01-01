# Download safety

This GUI starts a local yt-dlp process. It is limited to saving one video the user is allowed to keep.

## URL checks

- Only `http` and `https` URLs are accepted.
- Empty hosts, credentials in the URL, leading `-`, spaces, and control characters are rejected.
- URLs longer than 2048 characters are rejected.

## Process checks

- yt-dlp is started with an argument list. The shell is not used.
- The media URL is placed after `--`, so a URL cannot become an extra flag.
- User yt-dlp config files are ignored with `--ignore-config`.
- Only a binary whose file name looks like yt-dlp is executed.
- stdout and stderr are drained at the same time so a full pipe cannot freeze the process.
- Cancel stops the child process. Closing the page also cancels an active download.

## Files

- The save folder must be a non-empty path without control characters, and the directory must exist.
- `%` in the folder path is escaped before it is passed to yt-dlp.
- Output names use the video id to reduce collisions: `%(title).80B [%(id)s].%(ext)s`.
- `--no-overwrites` keeps an existing file instead of replacing it.
- `--no-playlist` blocks playlist downloads.

## What this app does not do

- Playlist ripping
- Cookie import
- DRM bypass
- Running an arbitrary user-selected binary

## License

This repository does not currently include a LICENSE file. Bundled FFmpeg and yt-dlp binaries keep their own upstream licenses.

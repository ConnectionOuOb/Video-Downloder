# Video Downloader

A Flutter GUI that saves a single video from an http or https URL with yt-dlp.

- [English](README.md)
- [繁體中文](README.zh-TW.md)

## Features

- Download one video at a time
- Choose a local save folder
- English and Traditional Chinese (繁體中文)
- Playlist downloads are disabled
- Cancel an in-progress download

## Requirements

- Flutter 3.x
- Desktop target: Windows, Linux, or macOS
- Windows: bundled `yt-dlp.exe` and FFmpeg in `assets/bin/Windows_x64`
- Linux and macOS: install `yt-dlp` and `ffmpeg` and keep them on `PATH`
- The web target cannot run yt-dlp

## Setup

```bash
git clone https://github.com/ConnectionOuOb/Video-Downloder.git
cd Video-Downloder
flutter pub get
flutter run -d linux
```

Use `windows` or `macos` instead of `linux` on those systems.

## Build

```bash
flutter build windows
flutter build linux
flutter build macos
```

## Tests

```bash
flutter analyze --no-fatal-infos
flutter test
```

Tests cover URL rejection, argument layout, save-folder checks, binary-name checks, and concurrent stdout/stderr draining.

## Use

Download only media you have the right to save. This app does not add playlist ripping, cookie import, or DRM bypass.

The URL must be http or https. The downloader ignores a user yt-dlp config file, refuses to overwrite an existing file, and writes names as `title [id].ext`.

See [docs/security.md](docs/security.md).

## Branches

- `main`: production
- `dev`: preview

## License

This repository does not currently include a LICENSE file. Bundled FFmpeg and yt-dlp binaries keep their own upstream licenses.

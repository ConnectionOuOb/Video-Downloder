# Video Downloader

A Flutter GUI that saves a single video from an http or https URL with yt-dlp.

## Features

- Download one video at a time
- Choose a local save folder
- English and Traditional Chinese (繁體中文)
- Playlist downloads are disabled

## Requirements

- Flutter 3.x
- Windows: bundled `yt-dlp.exe` and FFmpeg in `assets/bin/Windows_x64`
- Linux and macOS: install `yt-dlp` and `ffmpeg` and keep them on `PATH`

## Setup

```bash
git clone https://github.com/ConnectionOuOb/Video-Downloder.git
cd Video-Downloder
flutter pub get
flutter run
```

## Build

```bash
flutter build windows
flutter build linux
flutter build macos
```

## Tests

```bash
flutter analyze
flutter test
```

## Use

Download only media you have the right to save. This app does not add playlist ripping, cookie import, or DRM bypass.

## Branches

- `main`: production
- `dev`: preview

## License

This repository does not currently include a LICENSE file. Bundled FFmpeg and yt-dlp binaries keep their own upstream licenses.

---

# 影片下載器

以 Flutter 製作的圖形介面，使用 yt-dlp 從 http 或 https 網址儲存單支影片。

## 功能

- 一次下載一支影片
- 選擇本機儲存資料夾
- 英文與繁體中文
- 已停用播放清單下載

## 需求

- Flutter 3.x
- Windows：使用 `assets/bin/Windows_x64` 內建的 `yt-dlp.exe` 與 FFmpeg
- Linux 與 macOS：請自行安裝 `yt-dlp` 與 `ffmpeg`，並放在 `PATH`

## 安裝

```bash
git clone https://github.com/ConnectionOuOb/Video-Downloder.git
cd Video-Downloder
flutter pub get
flutter run
```

## 建置

```bash
flutter build windows
flutter build linux
flutter build macos
```

## 測試

```bash
flutter analyze
flutter test
```

## 使用說明

請只下載你有權儲存的媒體。本程式不提供播放清單擷取、Cookie 匯入或 DRM 繞過。

## 分支

- `main`：正式版
- `dev`：預覽版

## 授權

本儲存庫目前沒有 LICENSE 檔案。內建的 FFmpeg 與 yt-dlp 執行檔仍適用其上游授權。

# 影片下載器

以 Flutter 製作的圖形介面，使用 yt-dlp 從 http 或 https 網址儲存單支影片。

- [English](README.md)
- [繁體中文](README.zh-TW.md)

## 功能

- 一次下載一支影片
- 選擇本機儲存資料夾
- 英文與繁體中文
- 已停用播放清單下載
- 可取消進行中的下載

## 需求

- Flutter 3.x
- 桌面目標：Windows、Linux 或 macOS
- Windows：使用 `assets/bin/Windows_x64` 內建的 `yt-dlp.exe` 與 FFmpeg
- Linux 與 macOS：請自行安裝 `yt-dlp` 與 `ffmpeg`，並放在 `PATH`
- 網頁目標無法執行 yt-dlp

## 安裝

```bash
git clone https://github.com/ConnectionOuOb/Video-Downloder.git
cd Video-Downloder
flutter pub get
flutter run -d linux
```

在 Windows 或 macOS 上，請把 `linux` 換成對應的裝置名稱。

## 建置

```bash
flutter build windows
flutter build linux
flutter build macos
```

## 測試

```bash
flutter analyze --no-fatal-infos
flutter test
```

測試涵蓋網址拒絕、參數排列、儲存資料夾檢查、執行檔名稱檢查，以及同時讀取 stdout 與 stderr。

## 使用說明

請只下載你有權儲存的媒體。本程式不提供播放清單擷取、Cookie 匯入或 DRM 繞過。

網址必須是 http 或 https。下載器會忽略使用者的 yt-dlp 設定檔、不覆寫既有檔案，並以 `title [id].ext` 命名。

詳見 [docs/security.zh-TW.md](docs/security.zh-TW.md)。

## 分支

- `main`：正式版
- `dev`：預覽版

## 授權

本儲存庫目前沒有 LICENSE 檔案。內建的 FFmpeg 與 yt-dlp 執行檔仍適用其上游授權。

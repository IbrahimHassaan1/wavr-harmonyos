# 🎵 Wavr — HarmonyOS Music App

**DevEco Studio · ArkTS · ArkUI · Red & Black Matte**

Full-featured music app built natively for Huawei HarmonyOS.
Stream Creative Commons music instantly, or download any YouTube/Spotify track as MP3.

---

## 📱 Features

| Feature | Details |
|---|---|
| 🎶 Free Streaming | Jamendo API — thousands of CC-licensed tracks |
| ⬇️ YouTube Download | Paste any YouTube URL → MP3 on your device |
| 🎵 Spotify Download | Paste Spotify link → smart YouTube search + download |
| 🎛️ Genre Browse | 8 genres with color-coded tiles |
| ❤️ Liked Songs | Heart tracks, persisted via Preferences API |
| 📋 Playlists | Create, edit, delete custom playlists |
| 🕐 Recent History | Auto-tracks last 20 played |
| 🔀 Shuffle / Repeat | All three modes |
| 🔊 Background Playback | AVPlayer with `audioPlayback` background mode |
| 📲 Share Intent | Share from YouTube/Spotify app directly into Wavr |
| 🎨 Matte Red & Black | Custom design tokens, no Material/HIG defaults |

---

## 🗂️ Project Structure

```
WavrMusic/
├── AppScope/
│   ├── app.json5                     HarmonyOS app config
│   └── resources/base/element/
│       └── string.json               App name strings
│
├── entry/src/main/
│   ├── module.json5                  Module config + permissions
│   ├── ets/
│   │   ├── entryability/
│   │   │   └── EntryAbility.ets      App lifecycle + init
│   │   ├── common/
│   │   │   └── Constants.ets         Design tokens, layout, SK keys
│   │   ├── models/
│   │   │   └── Track.ets             Track, Playlist, DownloadTask
│   │   ├── services/
│   │   │   ├── ApiService.ets        Jamendo + backend HTTP
│   │   │   ├── PlayerService.ets     AVPlayer wrapper
│   │   │   ├── DownloadService.ets   Download queue
│   │   │   └── StorageService.ets    Preferences + AppStorage
│   │   ├── components/
│   │   │   ├── EqBars.ets            Animated equalizer bars
│   │   │   ├── TrackRow.ets          List track item
│   │   │   ├── TrackCard.ets         Card + shimmer skeleton
│   │   │   ├── MiniPlayer.ets        Persistent bottom player bar
│   │   │   ├── HomeTab.ets           Home screen tab
│   │   │   ├── SearchTab.ets         Search + URL detection
│   │   │   ├── LibraryTab.ets        Playlists / Liked / Recent
│   │   │   └── DownloadsTab.ets      Queue + saved tracks
│   │   └── pages/
│   │       ├── Index.ets             Main shell + tab bar
│   │       ├── NowPlayingPage.ets    Full-screen player
│   │       ├── GenrePage.ets         Genre track list
│   │       ├── PlaylistPage.ets      Playlist detail
│   │       └── SettingsPage.ets      Backend URL + setup guide
│   └── resources/base/
│       ├── element/
│       │   ├── color.json            All color tokens
│       │   └── string.json           All UI strings
│       └── profile/
│           └── main_pages.json       Router page registry
│
├── backend/
│   ├── server.py                     FastAPI download server
│   ├── requirements.txt
│   └── .env.example                  Spotify credentials template
│
├── build-profile.json5
├── oh-package.json5
└── hvigorfile.ts
```

---

## 🚀 DevEco Studio Setup

### Prerequisites
- **DevEco Studio** 4.1+ → https://developer.huawei.com/consumer/en/deveco-studio/
- **HarmonyOS SDK** API 12
- **Huawei Phone** with HarmonyOS 4.0+ (or emulator)
- **Huawei Developer Account** → https://developer.huawei.com

### Open the project
1. Launch DevEco Studio
2. **File → Open** → select the `WavrMusic/` folder
3. Wait for Gradle/hvigor sync to complete

### Configure signing (required for real device)
1. **File → Project Structure → Signing Configs**
2. Enable **Automatically generate signing**
3. Sign in with your Huawei Developer account
4. DevEco will create a debug certificate automatically

### Run on device
1. Enable **Developer Mode** on your Huawei phone:
   - Settings → About → tap Build Number 7 times
   - Settings → System & updates → Developer options → USB debugging ON
2. Connect phone via USB
3. Click **▶ Run** in DevEco Studio

### Run on emulator
1. **Tools → Device Manager → New Virtual Device**
2. Choose Phone → API 12
3. Start the emulator, then click Run

---

## 🖥️ Backend Server Setup

The backend converts YouTube/Spotify links to MP3 files streamed to the app.

### Prerequisites
- Python 3.10+
- FFmpeg:
  - **Windows:** `winget install Gyan.FFmpeg`
  - **macOS:** `brew install ffmpeg`
  - **Linux:** `sudo apt install ffmpeg`

### Install & run
```bash
cd WavrMusic/backend
pip install -r requirements.txt
python server.py
# → http://0.0.0.0:8000
```

### Optional: Spotify metadata
```bash
cp .env.example .env
# Edit .env with credentials from developer.spotify.com/dashboard
```

### Connect the app
1. Open Wavr → tap **Settings** (bottom nav, 5th icon)
2. Enter `http://YOUR_PC_IP:8000`
3. Tap **Save & Test Connection** → green = connected ✅

> Phone and server must be on the **same WiFi network**

---

## 📲 How to Download Music

### From Wavr Search tab:
1. Tap **Search**
2. Paste a YouTube or Spotify URL
3. Red banner appears: "YouTube link detected!" → tap it
4. Check **Downloads** tab for progress

### Via HarmonyOS Share (from YouTube/Browser):
1. Copy or share a YouTube URL
2. Select **Wavr** from the system share sheet
3. Download starts automatically

---

## 🎨 Design System

All colors defined in `Constants.ets` as the `C` object:

| Token | Hex | Use |
|---|---|---|
| `C.bg` | `#080808` | App background — pure matte black |
| `C.bg2` | `#161616` | Cards, inputs |
| `C.bg3` | `#1C1C1C` | Elevated surfaces |
| `C.crimson` | `#CC1122` | Primary brand accent |
| `C.crimsonSoft` | `#1ACC1122` | Soft tinted backgrounds |
| `C.t1` | `#F2F2F2` | Primary text |
| `C.t3` | `#666666` | Muted / secondary text |
| Font | SpaceGrotesk via system | All text |

---

## 🔑 Permissions Used

| Permission | Reason |
|---|---|
| `ohos.permission.INTERNET` | Stream + download music |
| `ohos.permission.READ_MEDIA` | Access local audio files |
| `ohos.permission.WRITE_MEDIA` | Save downloaded tracks |
| `ohos.permission.KEEP_BACKGROUND_RUNNING` | Background audio playback |
| `ohos.permission.ACCESS_NETWORK_STATE` | Network status checks |

---

## 🛠️ Troubleshooting

| Problem | Fix |
|---|---|
| Sync fails in DevEco | File → Sync Project with Hvigor Files |
| App won't install | Check signing config in Project Structure |
| No audio | Check HarmonyOS audio permissions in phone Settings |
| Backend offline | Verify same WiFi, correct IP, server running |
| Download fails | Run `ffmpeg -version` to verify FFmpeg is installed |
| Spotify wrong song | Add Spotify credentials to `backend/.env` |
| HTTP cleartext error | Already handled: usesCleartextTraffic in module.json5 |

---

## ⚠️ Legal Notice

- **Jamendo** tracks are Creative Commons — 100% legal for personal listening
- **YouTube/Spotify downloads** are for personal use only
- Do not distribute downloaded audio files
- Respect copyright law in your country

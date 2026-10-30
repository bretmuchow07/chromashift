# ChromaShift

ChromaShift is a dynamic wallpaper application built with Flutter that adapts your device's background based on the time of day. It allows you to schedule different wallpapers for specific atmospheric time slots, ensuring your device's look evolves seamlessly throughout your day.

## Features

- **Atmospheric Time Scheduling**: Create and customize time periods (Dawn, Morning, Afternoon, Evening, Night, or custom slots) and assign wallpapers to them.
- **Midnight-Crossing Support**: Correctly schedules time ranges spanning midnight (e.g. 21:00 to 05:00).
- **Proportional 24-Hour Timeline**: Interactive visual timeline representing the day's periods proportionally.
- **Dynamic Wallpaper Switching**: Automatically applies your chosen wallpaper to the Android home screen when entering an active period.
- **The Vault (Gallery Management)**: Upload, organize, and assign wallpapers to any time slot from a clean, modern interface.
- **Multi-Wallpaper Period Support**: Add multiple wallpapers to a period and select your active preferred wallpaper.
- **Persistent Preferences**: Full local persistence via SharedPreferences for slots, active preferences, alerts, and settings.
- **Dark & Light Mode**: Atmospheric glassmorphic UI adapting smoothly between themes.
- **Manual Overrides & Checkpoints**: Re-apply active wallpapers or checkpoint configuration states on demand.

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.7+) installed.
- Android device or emulator (API 26+) for live wallpaper application.

### Installation

1. **Clone the repository:**

   ```bash
   git clone https://github.com/yourusername/chromashift_flutter.git
   cd chromashift_flutter
   ```

2. **Install dependencies:**

   ```bash
   flutter pub get
   ```

3. **Run the app:**

   ```bash
   flutter run
   ```

## Usage

1. **Upload Wallpapers**: Go to the **Vault** tab and import images from your device.
2. **Assign to Periods**: Tap **ASSIGN** on any wallpaper in the Vault to select which time slot (Dawn, Morning, Afternoon, Evening, Night) will display it. Alternatively, tap **+** or **POPULATE PERIOD** directly in the **Schedule** tab.
3. **Select Active Wallpaper**: In the **Schedule** tab, tap any wallpaper in a slot's collection to mark it as the **ACTIVE** wallpaper for that period.
4. **Custom Slots**: Tap **+** in the **Schedule** tab to add custom slots with tailored atmospheric periods and start/end times.
5. **Activate Scheduler**: Toggle the clock icon in the top header or in **Settings** to activate automatic scheduling.

## Permissions & Platform Support

- **Android 13+ (API 33+)**: Uses `READ_MEDIA_IMAGES` for image access.
- **Android 12 and below**: Uses `READ_EXTERNAL_STORAGE`.
- **Wallpaper Setting**: Uses Android native `WallpaperManager` via the included `async_wallpaper` package.

## Built With

- **Flutter** — UI Toolkit
- **Provider** — State Management
- **Shared Preferences** — Local Storage
- **Lucide Icons** — Modern Iconography
- **Async Wallpaper** — Native Android wallpaper manipulation

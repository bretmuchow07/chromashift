# ChromaShift

ChromaShift is a dynamic wallpaper application built with Flutter that adapts your device's background based on the time of day. It allows you to schedule different wallpapers for specific time slots, ensuring your device's look evolves with your day.

## Features

- **Time-Based Scheduling**: Create custom time slots (e.g., Morning, Work, Evening, Night) and assign specific wallpapers to them.
- **Dynamic Wallpaper Switching**: The app automatically updates your device's home screen wallpaper based on the current time and your configured schedule.
- **Gallery Management**: Upload and manage your personal collection of wallpapers within the app.
- **Dark & Light Mode**: A seamless UI that adapts to your system preference or can be toggled manually.
- **Persistent Settings**: Your schedules and preferences are saved locally.

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed.
- An Android device or emulator (Wallpaper setting features are currently optimized for Android).

### Installation

1.  **Clone the repository:**

    ```bash
    git clone https://github.com/yourusername/chromashift_flutter.git
    cd chromashift_flutter
    ```

2.  **Install dependencies:**

    ```bash
    flutter pub get
    ```

3.  **Run the app:**

    ```bash
    flutter run
    ```

## Usage

1.  **Add Wallpapers**: Go to the **Wallpapers** tab and upload images from your device.
2.  **Create Schedule**: Navigate to the **Schedule** tab to define time slots (e.g., 09:00 - 17:00).
3.  **Assign Wallpapers**: Assign your uploaded wallpapers to the created time slots.
4.  **Activate**: Ensure the scheduler is enabled in the app settings or home screen toggle.

## Built With

- **Flutter** - UI Toolkit
- **Provider** - State Management
- **Shared Preferences** - Local Storage
- **Async Wallpaper** - Native wallpaper manipulation

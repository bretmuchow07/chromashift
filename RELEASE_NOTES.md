# ChromaShift v1.1.0 (Build 2) — Release Notes

**Release Date:** 2026-12-13  
**Version:** `1.1.0+2` (`versionName: 1.1.0`, `versionCode: 2`)  
**Previous Release:** `v1.0.0` (`1.0.0+1`)

---

## Highlights & New Features

- **Native Android Background Scheduling (`AlarmManager`)**
  - Added `BackgroundWallpaperScheduler`, `WallpaperAlarmReceiver`, `BootReceiver`, and the Flutter `BackgroundScheduler` `MethodChannel` bridge (`com.example.chromashift/background`).
  - Uses battery-friendly Doze alarms (`setAndAllowWhileIdle` on Android M+ / `set` on older versions) to switch wallpapers automatically at period boundaries without running persistent background services.
  - Automatically restores wallpaper schedules on device boot and package replacement (`ACTION_BOOT_COMPLETED`, `ACTION_MY_PACKAGE_REPLACED`) using bounded 30-second partial wake locks.

- **Private Sandboxed Wallpaper Storage**
  - Added `WallpaperFileService` to persist imported wallpapers inside the app's private internal documents directory (`wallpapers/`), protecting user wallpapers across reboots and cache purges.
  - Automatically deletes cached sandbox files when wallpapers are removed from the collection and tracks total sandbox storage usage in real time.

- **Zero Broad Storage Permissions on Android**
  - Removed `READ_EXTERNAL_STORAGE`, `READ_MEDIA_IMAGES`, and `SCHEDULE_EXACT_ALARM` permissions from `AndroidManifest.xml` (and updated the vendored `async_wallpaper` manifest), relying on the system image picker for scoped, user-selected media access.

- **Upgraded Home Screen & Interactive 24-Hour Timeline**
  - Added a compact live phone mockup preview displaying the active wallpaper, live clock/date overlay, and wallpaper name pill.
  - Added next-transition scheduling status, a quick Pause/Resume control when scheduling is paused, and an iOS platform notice explaining iOS wallpaper automation limits.
  - Upgraded the interactive 24-Hour Timeline with tap-to-inspect slot quick-view bottom sheets showing period hours, active wallpaper preview, and quick enable/disable toggle.

- **System & Privacy Diagnostics in Settings**
  - Added a **System & Privacy Status** section displaying live Background Scheduler health and next handoff time, Private Sandbox Storage footprint (`Zero Permissions`), and an Android Battery Optimization guidance dialog.
  - Added quick controls to **Re-apply Current Wallpaper**, **Sync Background Alarms**, and **Restore Default Schedule**.

- **Redesigned About Screen & Polish**
  - Rebuilt **About ChromaShift** with *How It Works*, *Built to Respect You* (privacy, battery, and permissions), and background-reliability tips.
  - Added tactile haptic feedback across navigation, switches, and wallpaper actions, plus refreshed splash screen assets across Android (including Android 12+), iOS, and Web.

---

## Reliability & Engineering Improvements

- **Defensive Model Serialization:** Updated `TimeSlot.fromJson` and `Wallpaper.fromJson` with defensive parsing and `activeWallpaperIndex` clamping, added `copyWith` and `activeWallpaper` helpers, and updated `getDefaultSlots()` to return fresh instances without mutating shared state.
- **Vendored Dependencies & Native Plugin Updates:** Vendored `lucide_icons` locally and updated the vendored `async_wallpaper` Android implementation (`AsyncWallpaperPlugin.java`).
- **Expanded Unit Tests:** Updated `test/widget_test.dart` to cover normal and midnight-crossing schedule matching, equal start/end time guardrails, JSON roundtrips, malformed JSON handling, and `getDefaultSlots()` isolation.

---

## Build & Signing Note

- Release builds configured in `android/app/build.gradle.kts` currently sign with the debug signing configuration (`signingConfig = signingConfigs.getByName("debug")`) and use `applicationId = "com.example.chromashift_flutter"`. Configure a release keystore and unique application ID before distributing to production stores.

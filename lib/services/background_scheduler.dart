import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Service providing communication between Flutter state and the native Android
/// background AlarmManager wallpaper scheduler.
class BackgroundScheduler {
  static const MethodChannel _channel = MethodChannel('com.example.chromashift/background');

  /// Notifies the native Android AlarmManager to compute the next period transition
  /// and schedule an exact alarm to switch wallpapers in the background.
  static Future<void> syncSchedule() async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await _channel.invokeMethod('syncSchedule');
      debugPrint('BackgroundScheduler: Native alarm schedule synced.');
    } on PlatformException catch (e) {
      debugPrint('BackgroundScheduler: Failed to sync schedule: $e');
    } catch (e) {
      debugPrint('BackgroundScheduler: Unexpected error syncing schedule: $e');
    }
  }

  /// Cancels any pending native wallpaper transition alarms.
  static Future<void> cancelSchedule() async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await _channel.invokeMethod('cancelSchedule');
      debugPrint('BackgroundScheduler: Native alarm schedule cancelled.');
    } on PlatformException catch (e) {
      debugPrint('BackgroundScheduler: Failed to cancel schedule: $e');
    } catch (e) {
      debugPrint('BackgroundScheduler: Unexpected error cancelling schedule: $e');
    }
  }

  /// Manually asks the native Android scheduler to check the active slot and apply the wallpaper.
  static Future<void> checkAndApplyNow() async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      await _channel.invokeMethod('checkAndApplyNow');
      debugPrint('BackgroundScheduler: checkAndApplyNow invoked.');
    } on PlatformException catch (e) {
      debugPrint('BackgroundScheduler: Failed checkAndApplyNow: $e');
    } catch (e) {
      debugPrint('BackgroundScheduler: Unexpected error in checkAndApplyNow: $e');
    }
  }
}

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/types.dart';
import '../constants.dart';
import 'package:async_wallpaper/async_wallpaper.dart';
import 'dart:io';
import 'package:flutter/services.dart';

class AppProvider with ChangeNotifier {
  List<TimeSlot> _slots = defaultSlots;
  bool _isSchedulingEnabled = true;
  String? _activeSlotId;
  List<Wallpaper> _uploadedWallpapers = [];
  bool _darkMode = true;
  String? _lastSetWallpaperId;
  bool _adaptiveAlerts = true;
  bool _neuralSmoothing = false;
  DateTime _currentTime = DateTime.now();
  Timer? _timer;

  List<TimeSlot> get slots => _slots;
  bool get isSchedulingEnabled => _isSchedulingEnabled;
  String? get activeSlotId => _activeSlotId;
  List<Wallpaper> get uploadedWallpapers => _uploadedWallpapers;
  bool get darkMode => _darkMode;
  DateTime get currentTime => _currentTime;

  bool get adaptiveAlerts => _adaptiveAlerts;

  bool get neuralSmoothing => _neuralSmoothing;

  TimeSlot? get activeSlot {
    try {
      return _slots.firstWhere((s) => s.id == _activeSlotId);
    } catch (_) {
      return null;
    }
  }

  Wallpaper? get currentWallpaper {
    final slot = activeSlot;
    if (slot == null || slot.wallpapers.isEmpty) return null;
    // Safety check for index
    if (slot.activeWallpaperIndex >= slot.wallpapers.length) {
      return slot.wallpapers[0];
    }
    return slot.wallpapers[slot.activeWallpaperIndex];
  }

  AppProvider() {
    _loadState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _currentTime = DateTime.now();
      _checkActiveSlot();
      notifyListeners();
    });
  }

  void _checkActiveSlot() {
    if (!_isSchedulingEnabled) return;

    final now = DateFormat('HH:mm').format(_currentTime);

    // Simple logic to find slot
    // This assumes slots cover 24h roughly or we check ranges
    for (final slot in _slots) {
      if (!slot.isEnabled) continue;

      final start = slot.startTime;
      final end = slot.endTime;

      bool isActive = false;
      if (start.compareTo(end) < 0) {
        // e.g. 08:00 to 12:00
        isActive = now.compareTo(start) >= 0 && now.compareTo(end) < 0;
      } else {
        // e.g. 21:00 to 05:00 (crosses midnight)
        isActive = now.compareTo(start) >= 0 || now.compareTo(end) < 0;
      }

      if (isActive) {
        if (_activeSlotId != slot.id) {
          _activeSlotId = slot.id;
          notifyListeners(); // Notify if changed
        }

        // Check for wallpaper update
        final wp = currentWallpaper;
        if (wp != null && wp.id != _lastSetWallpaperId) {
          _setDeviceWallpaper(wp);
        }

        return;
      }
    }
  }

  Future<void> _setDeviceWallpaper(Wallpaper wallpaper) async {
    // Only support Android for now as per plugin limitations/permissions
    if (!Platform.isAndroid) return;

    try {
      String result;
      // Check if it's a local file or network URL
      if (wallpaper.url.startsWith('http')) {
        result =
            await AsyncWallpaper.setWallpaper(
                  url: wallpaper.url,
                  wallpaperLocation: AsyncWallpaper.HOME_SCREEN,
                  goToHome: false,
                  toastDetails: ToastDetails.success(),
                  errorToastDetails: ToastDetails.error(),
                )
                ? 'Wallpaper set'
                : 'Failed to set wallpaper';
      } else {
        result =
            await AsyncWallpaper.setWallpaperFromFile(
                  filePath: wallpaper.url,
                  wallpaperLocation: AsyncWallpaper.HOME_SCREEN,
                  goToHome: false,
                  toastDetails: ToastDetails.success(),
                  errorToastDetails: ToastDetails.error(),
                )
                ? 'Wallpaper set'
                : 'Failed to set wallpaper';
      }
      print("Wallpaper result: $result");
      if (result == 'Wallpaper set') {
        _lastSetWallpaperId = wallpaper.id;
      }
    } on PlatformException catch (e) {
      print("Failed to set wallpaper: $e");
    }
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString(storageKey);
    if (saved != null) {
      try {
        final Map<String, dynamic> data = json.decode(saved);

        if (data['slots'] != null) {
          _slots =
              (data['slots'] as List).map((i) => TimeSlot.fromJson(i)).toList();
        }
        _isSchedulingEnabled = data['isSchedulingEnabled'] ?? true;
        _activeSlotId = data['activeSlotId'];
        if (data['uploadedWallpapers'] != null) {
          _uploadedWallpapers =
              (data['uploadedWallpapers'] as List)
                  .map((i) => Wallpaper.fromJson(i))
                  .toList();
        }
        _darkMode = data['darkMode'] ?? true;

        _adaptiveAlerts = data['adaptiveAlerts'] ?? true;

        _neuralSmoothing = data['neuralSmoothing'] ?? false;

        notifyListeners();
      } catch (e) {
        print("Error loading state: $e");
      }
    }
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'slots': _slots.map((s) => s.toJson()).toList(),
      'isSchedulingEnabled': _isSchedulingEnabled,
      'activeSlotId': _activeSlotId,
      'uploadedWallpapers': _uploadedWallpapers.map((w) => w.toJson()).toList(),
      'darkMode': _darkMode,
    };
    await prefs.setString(storageKey, json.encode(data));
  }

  void toggleScheduling() {
    _isSchedulingEnabled = !_isSchedulingEnabled;
    _saveState();
    notifyListeners();
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    _saveState();
    notifyListeners();
  }

  void toggleSlot(String id) {
    final index = _slots.indexWhere((s) => s.id == id);
    if (index != -1) {
      _slots[index].isEnabled = !_slots[index].isEnabled;
      _saveState();
      notifyListeners();
    }
  }

  void addUploadedWallpaper(Wallpaper wallpaper) {
    _uploadedWallpapers.add(wallpaper);
    _saveState();
    notifyListeners();
  }

  void removeUploadedWallpaper(String id) {
    _uploadedWallpapers.removeWhere((w) => w.id == id);
    _saveState();
    notifyListeners();
  }

  void assignWallpaperToSlot(Wallpaper wallpaper, String slotId) {
    final index = _slots.indexWhere((s) => s.id == slotId);
    if (index != -1) {
      // Avoid duplicates based on ID
      _slots[index].wallpapers.removeWhere((w) => w.id == wallpaper.id);
      _slots[index].wallpapers.add(wallpaper);
      _saveState();
      notifyListeners();
    }
  }

  void removeWallpaperFromSlot(String wallpaperId, String slotId) {
    final index = _slots.indexWhere((s) => s.id == slotId);
    if (index != -1) {
      _slots[index].wallpapers.removeWhere((w) => w.id == wallpaperId);
      _saveState();
      notifyListeners();
    }
  }

  // Slot CRUD operations
  void addSlot(TimeSlot slot) {
    _slots.add(slot);
    _saveState();
    notifyListeners();
  }

  void removeSlot(String id) {
    _slots.removeWhere((s) => s.id == id);
    _saveState();
    notifyListeners();
  }

  void updateSlot(TimeSlot updatedSlot) {
    final index = _slots.indexWhere((s) => s.id == updatedSlot.id);
    if (index != -1) {
      _slots[index] = updatedSlot;
      _saveState();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

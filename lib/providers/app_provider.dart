import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:async_wallpaper/async_wallpaper.dart';

import '../models/types.dart';
import '../constants.dart';
import '../services/background_scheduler.dart';
import '../services/wallpaper_file_service.dart';

class AppProvider with ChangeNotifier {
  List<TimeSlot> _slots = getDefaultSlots();
  bool _isSchedulingEnabled = true;
  String? _activeSlotId;
  List<Wallpaper> _uploadedWallpapers = [];
  bool _darkMode = true;
  String? _lastSetWallpaperId;
  bool _adaptiveAlerts = true;
  bool _neuralSmoothing = false;
  DateTime _currentTime = DateTime.now();
  Timer? _timer;
  bool _isInitialized = false;
  int _storageBytes = 0;

  List<TimeSlot> get slots => _slots;
  bool get isSchedulingEnabled => _isSchedulingEnabled;
  String? get activeSlotId => _activeSlotId;
  List<Wallpaper> get uploadedWallpapers => _uploadedWallpapers;
  bool get darkMode => _darkMode;
  DateTime get currentTime => _currentTime;
  bool get adaptiveAlerts => _adaptiveAlerts;
  bool get neuralSmoothing => _neuralSmoothing;
  bool get isInitialized => _isInitialized;
  int get storageBytes => _storageBytes;

  /// Calculates the next upcoming scheduled transition
  ({TimeSlot slot, DateTime triggerTime})? get nextTransition {
    if (!_isSchedulingEnabled || _slots.isEmpty) return null;
    final enabledSlots = _slots.where((s) => s.isEnabled).toList();
    if (enabledSlots.isEmpty) return null;

    final now = _currentTime;
    DateTime? nearest;
    TimeSlot? nearestSlot;

    for (final slot in enabledSlots) {
      final parts = slot.startTime.split(':');
      if (parts.length < 2) continue;
      final hour = int.tryParse(parts[0]) ?? 0;
      final min = int.tryParse(parts[1]) ?? 0;

      var candidate = DateTime(now.year, now.month, now.day, hour, min, 0);
      if (candidate.isBefore(now) || candidate.isAtSameMomentAs(now)) {
        candidate = candidate.add(const Duration(days: 1));
      }

      if (nearest == null || candidate.isBefore(nearest)) {
        nearest = candidate;
        nearestSlot = slot;
      }
    }

    if (nearest != null && nearestSlot != null) {
      return (slot: nearestSlot, triggerTime: nearest);
    }
    return null;
  }

  Future<void> refreshStorageBytes() async {
    _storageBytes = await WallpaperFileService.getTotalStorageBytes();
    notifyListeners();
  }

  TimeSlot? get activeSlot {
    if (_activeSlotId == null) return null;
    try {
      return _slots.firstWhere((s) => s.id == _activeSlotId);
    } catch (_) {
      return null;
    }
  }

  Wallpaper? get currentWallpaper {
    final slot = activeSlot;
    if (slot == null || slot.wallpapers.isEmpty) return null;
    return slot.activeWallpaper;
  }

  AppProvider() {
    _init();
  }

  Future<void> _init() async {
    await _loadState();
    _isInitialized = true;
    _checkActiveSlot();
    _startTimer();
    await BackgroundScheduler.syncSchedule();
    await refreshStorageBytes();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _currentTime = DateTime.now();
      _checkActiveSlot();
      notifyListeners();
    });
  }

  /// Determines whether [now] falls within [start] and [end].
  /// Correctly handles slots that cross midnight (e.g. 21:00 to 05:00)
  /// and guards against equal start/end times.
  static bool isTimeInSlot(String now, String start, String end) {
    if (start == end) return false;

    if (start.compareTo(end) < 0) {
      // Normal range e.g. 08:00 to 12:00
      return now.compareTo(start) >= 0 && now.compareTo(end) < 0;
    } else {
      // Midnight crossing e.g. 21:00 to 05:00
      return now.compareTo(start) >= 0 || now.compareTo(end) < 0;
    }
  }

  void _checkActiveSlot() {
    if (!_isSchedulingEnabled) {
      if (_activeSlotId != null) {
        _activeSlotId = null;
      }
      return;
    }

    final now = DateFormat('HH:mm').format(_currentTime);
    String? matchedSlotId;

    for (final slot in _slots) {
      if (!slot.isEnabled) continue;

      if (isTimeInSlot(now, slot.startTime, slot.endTime)) {
        matchedSlotId = slot.id;
        break;
      }
    }

    if (_activeSlotId != matchedSlotId) {
      _activeSlotId = matchedSlotId;
      _saveState();
    }

    // Check for wallpaper update if active slot has wallpaper
    final wp = currentWallpaper;
    if (wp != null && wp.id != _lastSetWallpaperId) {
      _setDeviceWallpaper(wp);
    }
  }

  Future<void> _setDeviceWallpaper(Wallpaper wallpaper) async {
    // Only support Android platform safely without crashing Web or other platforms
    if (kIsWeb) return;
    if (!Platform.isAndroid) return;

    try {
      bool success = false;
      if (wallpaper.url.startsWith('http://') || wallpaper.url.startsWith('https://')) {
        success = await AsyncWallpaper.setWallpaper(
          url: wallpaper.url,
          wallpaperLocation: AsyncWallpaper.HOME_SCREEN,
          goToHome: false,
          toastDetails: _adaptiveAlerts ? ToastDetails.success() : null,
          errorToastDetails: _adaptiveAlerts ? ToastDetails.error() : null,
        );
      } else {
        final file = File(wallpaper.url);
        if (await file.exists()) {
          success = await AsyncWallpaper.setWallpaperFromFile(
            filePath: wallpaper.url,
            wallpaperLocation: AsyncWallpaper.HOME_SCREEN,
            goToHome: false,
            toastDetails: _adaptiveAlerts ? ToastDetails.success() : null,
            errorToastDetails: _adaptiveAlerts ? ToastDetails.error() : null,
          );
        } else {
          debugPrint("ChromaShift: Wallpaper file does not exist: ${wallpaper.url}");
        }
      }

      if (success) {
        _lastSetWallpaperId = wallpaper.id;
        _saveState();
      }
    } on PlatformException catch (e) {
      debugPrint("ChromaShift: Failed to set device wallpaper: $e");
    } catch (e) {
      debugPrint("ChromaShift: Unexpected error setting wallpaper: $e");
    }
  }

  Future<void> _loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? saved = prefs.getString(storageKey);
      if (saved != null) {
        final Map<String, dynamic> data = json.decode(saved);

        if (data['slots'] != null) {
          final List list = data['slots'] as List;
          _slots = list.map((i) => TimeSlot.fromJson(i as Map<String, dynamic>)).toList();
        }

        _isSchedulingEnabled = data['isSchedulingEnabled'] as bool? ?? true;
        _activeSlotId = data['activeSlotId'] as String?;

        if (data['uploadedWallpapers'] != null) {
          final List wpList = data['uploadedWallpapers'] as List;
          _uploadedWallpapers = wpList.map((i) => Wallpaper.fromJson(i as Map<String, dynamic>)).toList();
        }

        _darkMode = data['darkMode'] as bool? ?? true;
        _adaptiveAlerts = data['adaptiveAlerts'] as bool? ?? true;
        _neuralSmoothing = data['neuralSmoothing'] as bool? ?? false;
        _lastSetWallpaperId = data['lastSetWallpaperId'] as String?;
      }
    } catch (e) {
      debugPrint("ChromaShift: Error loading state: $e");
    }
  }

  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'slots': _slots.map((s) => s.toJson()).toList(),
        'isSchedulingEnabled': _isSchedulingEnabled,
        'activeSlotId': _activeSlotId,
        'uploadedWallpapers': _uploadedWallpapers.map((w) => w.toJson()).toList(),
        'darkMode': _darkMode,
        'adaptiveAlerts': _adaptiveAlerts,
        'neuralSmoothing': _neuralSmoothing,
        'lastSetWallpaperId': _lastSetWallpaperId,
      };
      await prefs.setString(storageKey, json.encode(data));
      await BackgroundScheduler.syncSchedule();
    } catch (e) {
      debugPrint("ChromaShift: Error saving state: $e");
    }
  }

  void toggleScheduling() {
    _isSchedulingEnabled = !_isSchedulingEnabled;
    _checkActiveSlot();
    _saveState();
    notifyListeners();
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    _saveState();
    notifyListeners();
  }

  void toggleAdaptiveAlerts() {
    _adaptiveAlerts = !_adaptiveAlerts;
    _saveState();
    notifyListeners();
  }

  void toggleNeuralSmoothing() {
    _neuralSmoothing = !_neuralSmoothing;
    _saveState();
    notifyListeners();
  }

  void toggleSlot(String id) {
    final index = _slots.indexWhere((s) => s.id == id);
    if (index != -1) {
      _slots[index].isEnabled = !_slots[index].isEnabled;
      _checkActiveSlot();
      _saveState();
      notifyListeners();
    }
  }

  void addUploadedWallpaper(Wallpaper wallpaper) {
    _uploadedWallpapers.add(wallpaper);
    _saveState();
    refreshStorageBytes();
    notifyListeners();
  }

  void removeUploadedWallpaper(String id) {
    final toRemove = _uploadedWallpapers.where((w) => w.id == id).toList();
    for (final wp in toRemove) {
      WallpaperFileService.deleteWallpaperFile(wp.url);
    }
    _uploadedWallpapers.removeWhere((w) => w.id == id);

    // Also remove from any assigned slots to prevent broken references
    for (final slot in _slots) {
      slot.wallpapers.removeWhere((w) => w.id == id);
      if (slot.activeWallpaperIndex >= slot.wallpapers.length) {
        slot.activeWallpaperIndex = slot.wallpapers.isEmpty ? 0 : slot.wallpapers.length - 1;
      }
    }

    _saveState();
    refreshStorageBytes();
    notifyListeners();
  }

  void assignWallpaperToSlot(Wallpaper wallpaper, String slotId) {
    final index = _slots.indexWhere((s) => s.id == slotId);
    if (index != -1) {
      // Avoid duplicates
      _slots[index].wallpapers.removeWhere((w) => w.id == wallpaper.id);
      _slots[index].wallpapers.add(wallpaper);

      // If active slot, apply immediately
      if (_slots[index].id == _activeSlotId) {
        _setDeviceWallpaper(wallpaper);
      }

      _saveState();
      notifyListeners();
    }
  }

  void setActiveWallpaperForSlot(String slotId, int wallpaperIndex) {
    final index = _slots.indexWhere((s) => s.id == slotId);
    if (index != -1 && wallpaperIndex >= 0 && wallpaperIndex < _slots[index].wallpapers.length) {
      _slots[index].activeWallpaperIndex = wallpaperIndex;
      if (_slots[index].id == _activeSlotId) {
        final wp = _slots[index].wallpapers[wallpaperIndex];
        _setDeviceWallpaper(wp);
      }
      _saveState();
      notifyListeners();
    }
  }

  void removeWallpaperFromSlot(String wallpaperId, String slotId) {
    final index = _slots.indexWhere((s) => s.id == slotId);
    if (index != -1) {
      _slots[index].wallpapers.removeWhere((w) => w.id == wallpaperId);
      if (_slots[index].activeWallpaperIndex >= _slots[index].wallpapers.length) {
        _slots[index].activeWallpaperIndex =
            _slots[index].wallpapers.isEmpty ? 0 : _slots[index].wallpapers.length - 1;
      }
      _saveState();
      notifyListeners();
    }
  }

  void addSlot(TimeSlot slot) {
    _slots.add(slot);
    _checkActiveSlot();
    _saveState();
    notifyListeners();
  }

  void removeSlot(String id) {
    _slots.removeWhere((s) => s.id == id);
    if (_activeSlotId == id) {
      _activeSlotId = null;
    }
    _checkActiveSlot();
    _saveState();
    notifyListeners();
  }

  void updateSlot(TimeSlot updatedSlot) {
    final index = _slots.indexWhere((s) => s.id == updatedSlot.id);
    if (index != -1) {
      _slots[index] = updatedSlot;
      _checkActiveSlot();
      _saveState();
      notifyListeners();
    }
  }

  Future<void> checkpointState() async {
    await _saveState();
    notifyListeners();
  }

  void resetToDefaultSlots() {
    _slots = getDefaultSlots();
    _activeSlotId = null;
    _checkActiveSlot();
    _saveState();
    notifyListeners();
  }

  Future<void> forceApplyCurrentWallpaper() async {
    final wp = currentWallpaper;
    if (wp != null) {
      await _setDeviceWallpaper(wp);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

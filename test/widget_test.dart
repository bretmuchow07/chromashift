import 'package:flutter_test/flutter_test.dart';
import 'package:chromashift/models/types.dart';
import 'package:chromashift/constants.dart';
import 'package:chromashift/providers/app_provider.dart';

void main() {
  group('TimeSlot Scheduling Logic Tests', () {
    test('Normal time range matches correctly', () {
      // 08:00 to 12:00
      expect(AppProvider.isTimeInSlot('08:00', '08:00', '12:00'), isTrue);
      expect(AppProvider.isTimeInSlot('10:30', '08:00', '12:00'), isTrue);
      expect(AppProvider.isTimeInSlot('11:59', '08:00', '12:00'), isTrue);
      expect(AppProvider.isTimeInSlot('12:00', '08:00', '12:00'), isFalse);
      expect(AppProvider.isTimeInSlot('07:59', '08:00', '12:00'), isFalse);
      expect(AppProvider.isTimeInSlot('14:00', '08:00', '12:00'), isFalse);
    });

    test('Midnight-crossing time range matches correctly', () {
      // 21:00 to 05:00
      expect(AppProvider.isTimeInSlot('21:00', '21:00', '05:00'), isTrue);
      expect(AppProvider.isTimeInSlot('23:45', '21:00', '05:00'), isTrue);
      expect(AppProvider.isTimeInSlot('00:00', '21:00', '05:00'), isTrue);
      expect(AppProvider.isTimeInSlot('03:30', '21:00', '05:00'), isTrue);
      expect(AppProvider.isTimeInSlot('04:59', '21:00', '05:00'), isTrue);
      expect(AppProvider.isTimeInSlot('05:00', '21:00', '05:00'), isFalse);
      expect(AppProvider.isTimeInSlot('12:00', '21:00', '05:00'), isFalse);
    });

    test('Equal start and end time returns false to prevent infinite matching', () {
      expect(AppProvider.isTimeInSlot('10:00', '10:00', '10:00'), isFalse);
      expect(AppProvider.isTimeInSlot('12:00', '10:00', '10:00'), isFalse);
    });
  });

  group('Models Serialization and Safety Tests', () {
    test('Wallpaper toJson and fromJson roundtrip', () {
      final wp = Wallpaper(
        id: 'wp1',
        url: '/path/to/img.png',
        name: 'Mountain Sunset',
        isAiGenerated: true,
      );

      final json = wp.toJson();
      final restored = Wallpaper.fromJson(json);

      expect(restored.id, wp.id);
      expect(restored.url, wp.url);
      expect(restored.name, wp.name);
      expect(restored.isAiGenerated, isTrue);
    });

    test('TimeSlot fromJson handles malformed data defensively', () {
      final malformedJson = {
        'id': 'slot_test',
        'name': 'Test Slot',
        'startTime': '09:00',
        'endTime': '17:00',
        'type': 999, // Out of bounds enum
        'isEnabled': true,
        'wallpapers': null,
        'activeWallpaperIndex': 15, // Out of bounds index
      };

      final slot = TimeSlot.fromJson(malformedJson);
      expect(slot.id, 'slot_test');
      expect(slot.type, TimePeriodType.morning); // Fallback
      expect(slot.wallpapers, isEmpty);
      expect(slot.activeWallpaperIndex, 0); // Clamped
      expect(slot.activeWallpaper, isNull);
    });

    test('getDefaultSlots returns fresh instances and does not mutate shared state', () {
      final slots1 = getDefaultSlots();
      final slots2 = getDefaultSlots();

      expect(identical(slots1, slots2), isFalse);
      slots1.first.name = 'Modified Dawn';
      expect(slots2.first.name, 'Dawn');
    });
  });
}

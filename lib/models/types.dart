enum TimePeriodType { dawn, morning, afternoon, evening, night }

extension TimePeriodTypeExtension on TimePeriodType {
  String get displayName {
    switch (this) {
      case TimePeriodType.dawn:
        return 'Dawn';
      case TimePeriodType.morning:
        return 'Morning';
      case TimePeriodType.afternoon:
        return 'Afternoon';
      case TimePeriodType.evening:
        return 'Evening';
      case TimePeriodType.night:
        return 'Night';
    }
  }
}

class Wallpaper {
  final String id;
  final String url; // Local path or network URL
  final String name;
  final bool isAiGenerated;

  Wallpaper({
    required this.id,
    required this.url,
    required this.name,
    this.isAiGenerated = false,
  });

  Wallpaper copyWith({
    String? id,
    String? url,
    String? name,
    bool? isAiGenerated,
  }) {
    return Wallpaper(
      id: id ?? this.id,
      url: url ?? this.url,
      name: name ?? this.name,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'name': name,
    'isAiGenerated': isAiGenerated,
  };

  factory Wallpaper.fromJson(Map<String, dynamic> json) {
    return Wallpaper(
      id: json['id']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Untitled Wallpaper',
      isAiGenerated: json['isAiGenerated'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Wallpaper &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class TimeSlot {
  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final TimePeriodType type;
  bool isEnabled;
  List<Wallpaper> wallpapers;
  int activeWallpaperIndex;

  TimeSlot({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.type,
    required this.isEnabled,
    required this.wallpapers,
    this.activeWallpaperIndex = 0,
  });

  TimeSlot copyWith({
    String? id,
    String? name,
    String? startTime,
    String? endTime,
    TimePeriodType? type,
    bool? isEnabled,
    List<Wallpaper>? wallpapers,
    int? activeWallpaperIndex,
  }) {
    return TimeSlot(
      id: id ?? this.id,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      type: type ?? this.type,
      isEnabled: isEnabled ?? this.isEnabled,
      wallpapers: wallpapers ?? List.from(this.wallpapers),
      activeWallpaperIndex: activeWallpaperIndex ?? this.activeWallpaperIndex,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'startTime': startTime,
    'endTime': endTime,
    'type': type.index,
    'isEnabled': isEnabled,
    'wallpapers': wallpapers.map((w) => w.toJson()).toList(),
    'activeWallpaperIndex': activeWallpaperIndex,
  };

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    TimePeriodType parsedType;
    final dynamic rawType = json['type'];
    if (rawType is int && rawType >= 0 && rawType < TimePeriodType.values.length) {
      parsedType = TimePeriodType.values[rawType];
    } else {
      parsedType = TimePeriodType.morning;
    }

    final rawWallpapers = json['wallpapers'];
    final List<Wallpaper> parsedWallpapers = [];
    if (rawWallpapers is List) {
      for (final item in rawWallpapers) {
        if (item is Map<String, dynamic>) {
          parsedWallpapers.add(Wallpaper.fromJson(item));
        }
      }
    }

    final int rawIndex = json['activeWallpaperIndex'] as int? ?? 0;
    final int clampedIndex = (parsedWallpapers.isEmpty || rawIndex < 0 || rawIndex >= parsedWallpapers.length)
        ? 0
        : rawIndex;

    return TimeSlot(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Slot',
      startTime: json['startTime']?.toString() ?? '00:00',
      endTime: json['endTime']?.toString() ?? '00:00',
      type: parsedType,
      isEnabled: json['isEnabled'] as bool? ?? true,
      wallpapers: parsedWallpapers,
      activeWallpaperIndex: clampedIndex,
    );
  }

  Wallpaper? get activeWallpaper {
    if (wallpapers.isEmpty) return null;
    if (activeWallpaperIndex >= 0 && activeWallpaperIndex < wallpapers.length) {
      return wallpapers[activeWallpaperIndex];
    }
    return wallpapers.first;
  }
}

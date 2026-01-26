enum TimePeriodType { dawn, morning, afternoon, evening, night }

class Wallpaper {
  final String id;
  final String url; // For web/local, this might be a path or a data URL
  final String name;
  final bool isAiGenerated;

  Wallpaper({
    required this.id,
    required this.url,
    required this.name,
    this.isAiGenerated = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'name': name,
    'isAiGenerated': isAiGenerated,
  };

  factory Wallpaper.fromJson(Map<String, dynamic> json) {
    return Wallpaper(
      id: json['id'],
      url: json['url'],
      name: json['name'],
      isAiGenerated: json['isAiGenerated'] ?? false,
    );
  }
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
    return TimeSlot(
      id: json['id'],
      name: json['name'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      type: TimePeriodType.values[json['type']],
      isEnabled: json['isEnabled'],
      wallpapers:
          (json['wallpapers'] as List)
              .map((i) => Wallpaper.fromJson(i))
              .toList(),
      activeWallpaperIndex: json['activeWallpaperIndex'] ?? 0,
    );
  }
}

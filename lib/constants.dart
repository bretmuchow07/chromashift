import 'package:flutter/material.dart';
import 'package:chromashift/models/types.dart';

const String storageKey = 'chromashift-storage-v1';

final List<TimeSlot> defaultSlots = [
  TimeSlot(
    id: 'dawn',
    name: 'Dawn',
    startTime: '05:00',
    endTime: '08:00',
    type: TimePeriodType.dawn,
    isEnabled: true,
    wallpapers: [],
    activeWallpaperIndex: 0,
  ),
  TimeSlot(
    id: 'morning',
    name: 'Morning',
    startTime: '08:00',
    endTime: '12:00',
    type: TimePeriodType.morning,
    isEnabled: true,
    wallpapers: [],
    activeWallpaperIndex: 0,
  ),
  TimeSlot(
    id: 'afternoon',
    name: 'Afternoon',
    startTime: '12:00',
    endTime: '17:00',
    type: TimePeriodType.afternoon,
    isEnabled: true,
    wallpapers: [],
    activeWallpaperIndex: 0,
  ),
  TimeSlot(
    id: 'evening',
    name: 'Evening',
    startTime: '17:00',
    endTime: '21:00',
    type: TimePeriodType.evening,
    isEnabled: true,
    wallpapers: [],
    activeWallpaperIndex: 0,
  ),
  TimeSlot(
    id: 'night',
    name: 'Night',
    startTime: '21:00',
    endTime: '05:00',
    type: TimePeriodType.night,
    isEnabled: true,
    wallpapers: [],
    activeWallpaperIndex: 0,
  ),
];

// Colors
const Color colorGunmetal = Color(0xFF01242D);
const Color colorCaribbeanCurrent = Color(0xFF3E6B75);
const Color colorPersianOrange = Color(0xFFE29860);
const Color colorBrown = Color(0xFFA55316);
const Color colorBistre = Color(0xFF2F1D15);

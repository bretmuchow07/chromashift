import 'package:flutter/material.dart';
import 'package:chromashift/models/types.dart';

const String storageKey = 'chromashift-storage-v1';

List<TimeSlot> getDefaultSlots() => [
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

// Backward-compatible getter that returns new instances
List<TimeSlot> get defaultSlots => getDefaultSlots();

// Theme Colors
const Color colorGunmetal = Color(0xFF071B20);
const Color colorSurfaceDark = Color(0xFF0C252B);
const Color colorSurfaceLight = Colors.white;

const Color colorCaribbeanCurrent = Color(0xFF38808E);
const Color colorPersianOrange = Color(0xFFDF7B38);
const Color colorBrown = Color(0xFFA55316);
const Color colorBistre = Color(0xFF1E140F);

// Accessible Text Colors (WCAG AA Compliant)
const Color textPrimaryDark = Color(0xFFF8FAFC);
const Color textSecondaryDark = Color(0xFF94A3B8);
const Color textPrimaryLight = Color(0xFF0F172A);
const Color textSecondaryLight = Color(0xFF64748B);

// Subtle Border Colors
const Color borderDark = Color(0xFF183840);
const Color borderLight = Color(0xFFE2E8F0);

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../models/types.dart';
import '../widgets/glass_container.dart';
import '../constants.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  int _calculateSlotFlex(TimeSlot slot) {
    try {
      final startParts = slot.startTime.split(':');
      final endParts = slot.endTime.split(':');
      final startMinutes = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
      final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);

      int diff = endMinutes - startMinutes;
      if (diff <= 0) {
        diff += 24 * 60; // Crosses midnight
      }
      final hours = (diff / 60).round();
      return hours.clamp(1, 12);
    } catch (_) {
      return 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;
    final activeSlot = provider.activeSlot;
    final currentWallpaper = provider.currentWallpaper;

    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 84),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Current Period Card
          GlassContainer(
            isDarkMode: isDarkMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  activeSlot?.name ?? (provider.isSchedulingEnabled ? 'Off Schedule' : 'Schedule Paused'),
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: primaryTextColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: provider.isSchedulingEnabled && activeSlot != null
                                      ? colorPersianOrange.withValues(alpha: 0.15)
                                      : (isDarkMode ? Colors.white10 : Colors.black12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  provider.isSchedulingEnabled && activeSlot != null ? 'Active' : 'Paused',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: provider.isSchedulingEnabled && activeSlot != null
                                        ? colorPersianOrange
                                        : secondaryTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            activeSlot != null
                                ? '${activeSlot.startTime} to ${activeSlot.endTime}'
                                : 'No period scheduled for this time',
                            style: TextStyle(
                              fontSize: 13,
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorPersianOrange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        (activeSlot?.type == TimePeriodType.evening ||
                                activeSlot?.type == TimePeriodType.night)
                            ? LucideIcons.moon
                            : LucideIcons.sun,
                        color: colorPersianOrange,
                        size: 22,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Wallpaper Preview Frame
                AspectRatio(
                  aspectRatio: 9 / 16,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDarkMode ? borderDark : borderLight,
                        width: 1,
                      ),
                      color: isDarkMode ? const Color(0xFF041216) : const Color(0xFFF1F5F9),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: currentWallpaper != null
                        ? (currentWallpaper.url.startsWith('http')
                            ? Image.network(
                                currentWallpaper.url,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Center(
                                  child: Icon(
                                    LucideIcons.imageOff,
                                    color: secondaryTextColor,
                                    size: 36,
                                  ),
                                ),
                              )
                            : Image.file(
                                File(currentWallpaper.url),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Center(
                                  child: Icon(
                                    LucideIcons.imageOff,
                                    color: secondaryTextColor,
                                    size: 36,
                                  ),
                                ),
                              ))
                        : Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.image,
                                  size: 36,
                                  color: secondaryTextColor,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No wallpaper assigned',
                                  style: TextStyle(
                                    color: primaryTextColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Assign images in Schedule or Gallery',
                                  style: TextStyle(
                                    color: secondaryTextColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                // Card Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.clock,
                          size: 14,
                          color: colorPersianOrange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          activeSlot != null
                              ? 'Next period starts at ${activeSlot.endTime}'
                              : 'Waiting for scheduled slot',
                          style: TextStyle(
                            fontSize: 12,
                            color: secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${activeSlot?.wallpapers.length ?? 0} ${activeSlot?.wallpapers.length == 1 ? "wallpaper" : "wallpapers"}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 24-Hour Timeline Section
          Text(
            'Timeline',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: primaryTextColor,
            ),
          ),
          const SizedBox(height: 10),

          GlassContainer(
            isDarkMode: isDarkMode,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: SizedBox(
              height: 42,
              child: Row(
                children: provider.slots.map((slot) {
                  final isActive = slot.id == provider.activeSlotId;
                  final flex = _calculateSlotFlex(slot);

                  return Expanded(
                    flex: flex,
                    child: Tooltip(
                      message: '${slot.name} (${slot.startTime} – ${slot.endTime})',
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isActive
                              ? colorPersianOrange
                              : (isDarkMode
                                  ? const Color(0xFF133842)
                                  : const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isActive
                                ? Colors.white.withValues(alpha: 0.8)
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            slot.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                              color: isActive
                                  ? Colors.white
                                  : (isDarkMode ? Colors.white70 : textPrimaryLight),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

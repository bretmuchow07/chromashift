import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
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

  IconData _getSlotIcon(TimePeriodType type) {
    switch (type) {
      case TimePeriodType.dawn:
        return LucideIcons.sunrise;
      case TimePeriodType.morning:
      case TimePeriodType.afternoon:
        return LucideIcons.sun;
      case TimePeriodType.evening:
        return LucideIcons.sunset;
      case TimePeriodType.night:
        return LucideIcons.moon;
    }
  }

  void _showSlotQuickView(BuildContext context, AppProvider provider, TimeSlot slot) {
    HapticFeedback.lightImpact();
    final isDarkMode = provider.darkMode;
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF0C252B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final activeWp = slot.activeWallpaper;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colorPersianOrange.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_getSlotIcon(slot.type), color: colorPersianOrange, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slot.name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: primaryTextColor,
                              ),
                            ),
                            Text(
                              '${slot.startTime} – ${slot.endTime}',
                              style: TextStyle(fontSize: 13, color: secondaryTextColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(LucideIcons.x, size: 20, color: secondaryTextColor),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (activeWp != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 120,
                      width: double.infinity,
                      child: (activeWp.url.startsWith('http'))
                          ? Image.network(activeWp.url, fit: BoxFit.cover)
                          : Image.file(File(activeWp.url), fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Active wallpaper: ${activeWp.name}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryTextColor),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkMode ? const Color(0xFF071B20) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.imageOff, color: secondaryTextColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No wallpaper assigned to this slot yet.',
                            style: TextStyle(fontSize: 13, color: secondaryTextColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Period Active in Schedule',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor),
                    ),
                    Switch(
                      value: slot.isEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: colorPersianOrange,
                      onChanged: (val) {
                        HapticFeedback.lightImpact();
                        provider.toggleSlot(slot.id);
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;
    final activeSlot = provider.activeSlot;
    final currentWallpaper = provider.currentWallpaper;
    final nextTransition = provider.nextTransition;

    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 84),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // iOS Platform Notice
          if (!kIsWeb && Platform.isIOS)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF1E2818) : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDarkMode ? const Color(0xFF425624) : const Color(0xFFF59E0B),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.info, color: Color(0xFFD97706), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'iOS sandboxing restricts automated wallpaper changing. Use the Wallpapers tab to export to your device Photos or set up an iOS Shortcut.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDarkMode ? const Color(0xFFD1E7B7) : const Color(0xFF92400E),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Current Period & Preview Card
          GlassContainer(
            isDarkMode: isDarkMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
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
                                : 'No period active at this hour',
                            style: TextStyle(
                              fontSize: 13,
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!provider.isSchedulingEnabled)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: colorPersianOrange.withValues(alpha: 0.15),
                          foregroundColor: colorPersianOrange,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          provider.toggleScheduling();
                        },
                        icon: const Icon(LucideIcons.play, size: 14),
                        label: const Text('Resume', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorPersianOrange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _getSlotIcon(activeSlot?.type ?? TimePeriodType.morning),
                          color: colorPersianOrange,
                          size: 22,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Compact Phone Mockup Frame (Constrained to 240px to keep layout balanced)
                Center(
                  child: Container(
                    height: 240,
                    width: 145,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDarkMode ? const Color(0xFF264952) : const Color(0xFFCBD5E1),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDarkMode ? 0.4 : 0.1),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      color: isDarkMode ? const Color(0xFF041216) : const Color(0xFFF1F5F9),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Wallpaper Image or Placeholder
                        if (currentWallpaper != null)
                          (currentWallpaper.url.startsWith('http')
                              ? Image.network(
                                  currentWallpaper.url,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Center(
                                    child: Icon(LucideIcons.imageOff, color: secondaryTextColor, size: 28),
                                  ),
                                )
                              : Image.file(
                                  File(currentWallpaper.url),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Center(
                                    child: Icon(LucideIcons.imageOff, color: secondaryTextColor, size: 28),
                                  ),
                                ))
                        else
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(LucideIcons.image, size: 28, color: secondaryTextColor),
                                  const SizedBox(height: 8),
                                  Text(
                                    'No Wallpaper',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: primaryTextColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        // Realistic Phone Status Bar & Clock Overlay
                        Positioned(
                          top: 8,
                          left: 0,
                          right: 0,
                          child: Column(
                            children: [
                              // Speaker Slit / Notch
                              Container(
                                width: 36,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                DateFormat('HH:mm').format(provider.currentTime),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(color: Colors.black54, blurRadius: 6),
                                  ],
                                ),
                              ),
                              Text(
                                DateFormat('EEE, MMM d').format(provider.currentTime),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white70,
                                  shadows: [
                                    Shadow(color: Colors.black54, blurRadius: 4),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Wallpaper Name Pill at Bottom
                        if (currentWallpaper != null)
                          Positioned(
                            bottom: 10,
                            left: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                currentWallpaper.name,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Card Footer with Next Transition Countdown
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.clock,
                          size: 14,
                          color: colorPersianOrange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          nextTransition != null
                              ? 'Next: ${nextTransition.slot.name} at ${nextTransition.slot.startTime}'
                              : (activeSlot != null
                                  ? 'Next period at ${activeSlot.endTime}'
                                  : 'Schedule is paused'),
                          style: TextStyle(
                            fontSize: 12,
                            color: secondaryTextColor,
                            fontWeight: FontWeight.w500,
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

          // 24-Hour Timeline Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '24-Hour Timeline',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: primaryTextColor,
                ),
              ),
              Text(
                'Tap to inspect',
                style: TextStyle(
                  fontSize: 12,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Interactive 24-Hour Timeline Bar
          GlassContainer(
            isDarkMode: isDarkMode,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: SizedBox(
              height: 48,
              child: Row(
                children: provider.slots.map((slot) {
                  final isActive = slot.id == provider.activeSlotId;
                  final flex = _calculateSlotFlex(slot);

                  return Expanded(
                    flex: flex,
                    child: Tooltip(
                      message: '${slot.name}: ${slot.startTime} – ${slot.endTime} (${slot.wallpapers.length} wallpapers)',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _showSlotQuickView(context, provider, slot),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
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
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _getSlotIcon(slot.type),
                                  size: 14,
                                  color: isActive
                                      ? Colors.white
                                      : (isDarkMode ? Colors.white70 : colorGunmetal),
                                ),
                                if (flex >= 3) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    slot.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                                      color: isActive
                                          ? Colors.white
                                          : (isDarkMode ? Colors.white70 : textPrimaryLight),
                                    ),
                                  ),
                                ],
                              ],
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

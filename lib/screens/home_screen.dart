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

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;
    final activeSlot = provider.activeSlot;
    final currentWallpaper = provider.currentWallpaper;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 10, bottom: 80),
      child: Column(
        children: [
          // Active Now Card
          GlassContainer(
            isDarkMode: isDarkMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ACTIVE NOW',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: colorPersianOrange,
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              activeSlot?.name ?? 'Searching...',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color:
                                    isDarkMode ? Colors.white : colorGunmetal,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: colorPersianOrange,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorPersianOrange.withValues(
                          alpha: isDarkMode ? 0.1 : 0.2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        (activeSlot?.type == TimePeriodType.evening ||
                                activeSlot?.type == TimePeriodType.night)
                            ? LucideIcons.moon
                            : LucideIcons.sun,
                        color: colorPersianOrange,
                        size: 24,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Wallpaper Preview
                AspectRatio(
                  aspectRatio: 9 / 16,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color:
                            isDarkMode
                                ? colorCaribbeanCurrent.withValues(alpha: 0.3)
                                : colorPersianOrange.withValues(alpha: 0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 10),
                        ),
                      ],
                      color:
                          isDarkMode
                              ? colorBistre
                              : colorPersianOrange.withValues(alpha: 0.05),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child:
                        currentWallpaper != null
                            ? (currentWallpaper.url.startsWith('http') ||
                                    currentWallpaper.url.startsWith('https')
                                ? Image.network(
                                  currentWallpaper.url,
                                  fit: BoxFit.cover,
                                )
                                : Image.file(
                                  File(currentWallpaper.url),
                                  fit: BoxFit.cover,
                                ))
                            : Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.plus,
                                    size: 40,
                                    color: colorCaribbeanCurrent,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Void assigned to this slot',
                                    style: TextStyle(
                                      color: colorCaribbeanCurrent.withValues(
                                        alpha: 0.6,
                                      ),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                  ),
                ),

                const SizedBox(height: 24),

                // Footer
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
                        const SizedBox(width: 8),
                        Text(
                          'Handoff at ${activeSlot?.endTime ?? "--:--"}',
                          style: TextStyle(
                            fontSize: 12,
                            color:
                                isDarkMode
                                    ? Colors.white.withValues(alpha: 0.6)
                                    : colorGunmetal.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${activeSlot?.wallpapers.length ?? 0} Assets',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? colorCaribbeanCurrent : colorBrown,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 16),
                child: Text(
                  'ATMOSPHERIC TIMELINE',
                  style: TextStyle(
                    color: colorPersianOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              GlassContainer(
                isDarkMode: isDarkMode,
                padding: const EdgeInsets.all(8),
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children:
                        provider.slots.map((slot) {
                          final isActive = slot.id == provider.activeSlotId;
                          // Determine flex logic roughly
                          int flex = 1;
                          if (slot.type == TimePeriodType.morning ||
                              slot.type == TimePeriodType.night)
                            flex = 2;

                          return Expanded(
                            flex: flex,
                            child: GestureDetector(
                              // In real app maybe click to jump to schedule
                              onTap: () {},
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      isActive
                                          ? colorPersianOrange
                                          : isDarkMode
                                          ? colorCaribbeanCurrent.withValues(
                                            alpha: 0.2,
                                          )
                                          : colorPersianOrange.withValues(
                                            alpha: 0.15,
                                          ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow:
                                      isActive
                                          ? [
                                            BoxShadow(
                                              color: colorPersianOrange
                                                  .withValues(alpha: 0.3),
                                              blurRadius: 8,
                                            ),
                                          ]
                                          : null,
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
        ],
      ),
    );
  }
}

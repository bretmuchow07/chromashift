import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../models/types.dart';
import '../widgets/glass_container.dart';
import '../widgets/edit_slot_dialog.dart';
import '../constants.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;

    return ListView.separated(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 10, bottom: 80),
      itemCount: provider.slots.length + 1, // Header + slots
      separatorBuilder: (ctx, i) => const SizedBox(height: 24),
      itemBuilder: (ctx, index) {
        if (index == 0) {
          // Header
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Scheduling',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : colorGunmetal,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorPersianOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorPersianOrange.withValues(alpha: 0.3),
                  ),
                ),
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder:
                          (context) => EditSlotDialog(
                            isDarkMode: isDarkMode,
                            onSave: (newSlot) {
                              provider.addSlot(newSlot);
                            },
                          ),
                    );
                  },
                  child: const Icon(
                    LucideIcons.plus,
                    color: colorPersianOrange,
                    size: 22,
                  ),
                ),
              ),
            ],
          );
        }

        final slot = provider.slots[index - 1];
        return _SlotCard(
          slot: slot,
          isDarkMode: isDarkMode,
          provider: provider,
        );
      },
    );
  }
}

class _SlotCard extends StatelessWidget {
  final TimeSlot slot;
  final bool isDarkMode;
  final AppProvider provider;

  const _SlotCard({
    required this.slot,
    required this.isDarkMode,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: slot.isEnabled ? 1.0 : 0.5,
      child: GlassContainer(
        isDarkMode: isDarkMode,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      slot.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : colorGunmetal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${slot.startTime} — ${slot.endTime}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? colorCaribbeanCurrent : colorBrown,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    // Edit Button
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder:
                              (context) => EditSlotDialog(
                                slot: slot,
                                isDarkMode: isDarkMode,
                                onSave: (updatedSlot) {
                                  provider.updateSlot(updatedSlot);
                                },
                              ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color:
                              isDarkMode
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          LucideIcons.pencil,
                          size: 18,
                          color:
                              isDarkMode
                                  ? Colors.white70
                                  : colorCaribbeanCurrent,
                        ),
                      ),
                    ),
                    // Delete Button
                    GestureDetector(
                      onTap: () {
                        // Confirm deletion
                        showDialog(
                          context: context,
                          builder:
                              (ctx) => AlertDialog(
                                backgroundColor:
                                    isDarkMode
                                        ? const Color(0xFF1A1A1A)
                                        : Colors.white,
                                title: Text(
                                  'Delete Slot?',
                                  style: TextStyle(
                                    color:
                                        isDarkMode
                                            ? Colors.white
                                            : colorGunmetal,
                                  ),
                                ),
                                content: Text(
                                  'Are you sure you want to delete "${slot.name}"?',
                                  style: TextStyle(
                                    color:
                                        isDarkMode
                                            ? Colors.white70
                                            : Colors.black87,
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      provider.removeSlot(slot.id);
                                      Navigator.of(ctx).pop();
                                    },
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color:
                              isDarkMode
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          LucideIcons.trash2,
                          size: 18,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                    // Scheduling Toggle
                    GestureDetector(
                      onTap: () => provider.toggleSlot(slot.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color:
                              slot.isEnabled
                                  ? colorPersianOrange
                                  : isDarkMode
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                slot.isEnabled
                                    ? Colors.transparent
                                    : Colors.grey.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(
                          LucideIcons.checkCircle2,
                          size: 20,
                          color: slot.isEnabled ? Colors.white : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Wallpapers Row
            if (slot.wallpapers.isNotEmpty)
              SizedBox(
                height: 160,
                child: Row(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: slot.wallpapers.length + 1,
                        separatorBuilder: (c, i) => const SizedBox(width: 16),
                        itemBuilder: (c, i) {
                          if (i == slot.wallpapers.length) {
                            // Add button at end of list
                            return _AddButton(
                              isDarkMode: isDarkMode,
                              onTap: () {
                                // Usually would open logic to add from gallery
                              },
                            );
                          }
                          final wp = slot.wallpapers[i];
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: SizedBox(
                                  width: 90,
                                  height: 160,
                                  child:
                                      wp.url.startsWith('http')
                                          ? Image.network(
                                            wp.url,
                                            fit: BoxFit.cover,
                                          )
                                          : Image.file(
                                            File(wp.url),
                                            fit: BoxFit.cover,
                                          ),
                                ),
                              ),
                              Positioned(
                                top: -5,
                                right: -5,
                                child: GestureDetector(
                                  onTap:
                                      () => provider.removeWallpaperFromSlot(
                                        wp.id,
                                        slot.id,
                                      ),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      LucideIcons.trash2,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              )
            else
              GestureDetector(
                onTap: () {
                  // Navigate to gallery usually, but basic tap here
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  decoration: BoxDecoration(
                    border: Border.all(
                      style:
                          BorderStyle
                              .solid, // Dashed unsupported directly easily without pkg, solid fine
                      color:
                          isDarkMode
                              ? colorCaribbeanCurrent.withValues(alpha: 0.3)
                              : colorPersianOrange.withValues(alpha: 0.3),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    color:
                        isDarkMode
                            ? colorCaribbeanCurrent.withValues(alpha: 0.05)
                            : colorPersianOrange.withValues(alpha: 0.05),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        LucideIcons.plus,
                        size: 24,
                        color: colorCaribbeanCurrent,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'POPULATE PERIOD',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.0,
                          color: colorCaribbeanCurrent.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onTap;

  const _AddButton({required this.isDarkMode, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isDarkMode
                    ? colorCaribbeanCurrent.withValues(alpha: 0.3)
                    : colorPersianOrange.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: const Center(
          child: Icon(LucideIcons.plus, size: 30, color: colorCaribbeanCurrent),
        ),
      ),
    );
  }
}

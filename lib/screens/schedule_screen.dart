import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/app_provider.dart';
import '../models/types.dart';
import '../widgets/glass_container.dart';
import '../widgets/edit_slot_dialog.dart';
import '../constants.dart';
import '../services/wallpaper_file_service.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  void _showAssignWallpaperSheet(
    BuildContext context,
    AppProvider provider,
    TimeSlot slot,
  ) {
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
        final vault = provider.uploadedWallpapers;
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
                    Text(
                      'Add to ${slot.name}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: primaryTextColor,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        LucideIcons.x,
                        size: 20,
                        color: secondaryTextColor,
                      ),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (vault.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Icon(
                          LucideIcons.image,
                          size: 36,
                          color: secondaryTextColor,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No wallpapers in your library',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: primaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Import photos directly from your device.',
                          style: TextStyle(
                            fontSize: 12,
                            color: secondaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: colorPersianOrange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(LucideIcons.upload, size: 16),
                          label: const Text('Browse Device'),
                          onPressed: () async {
                            final result = await FilePicker.platform.pickFiles(
                              type: FileType.image,
                            );
                            if (result != null && result.files.single.path != null) {
                              final pickedFile = result.files.single;
                              final persistedPath = await WallpaperFileService.persistPickedImage(
                                sourcePath: pickedFile.path!,
                                fileName: pickedFile.name,
                              );
                              final newWp = Wallpaper(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                url: persistedPath,
                                name: pickedFile.name,
                              );
                              provider.addUploadedWallpaper(newWp);
                              provider.assignWallpaperToSlot(newWp, slot.id);
                              if (ctx.mounted) Navigator.pop(ctx);
                            }
                          },
                        ),
                      ],
                    ),
                  )
                else ...[
                  Text(
                    'Select from Wallpapers',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 140,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: vault.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (c, idx) {
                        final wp = vault[idx];
                        final isAlreadyAssigned = slot.wallpapers.any((w) => w.id == wp.id);

                        return GestureDetector(
                          onTap: () {
                            provider.assignWallpaperToSlot(wp, slot.id);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Added "${wp.name}" to ${slot.name}'),
                                backgroundColor: colorPersianOrange,
                              ),
                            );
                          },
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 80,
                                  height: 140,
                                  child: wp.url.startsWith('http')
                                      ? Image.network(
                                          wp.url,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Center(
                                            child: Icon(LucideIcons.imageOff, color: secondaryTextColor),
                                          ),
                                        )
                                      : Image.file(
                                          File(wp.url),
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Center(
                                            child: Icon(LucideIcons.imageOff, color: secondaryTextColor),
                                          ),
                                        ),
                                ),
                              ),
                              if (isAlreadyAssigned)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        LucideIcons.check,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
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
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;

    return ListView.separated(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 84),
      itemCount: provider.slots.length + 1,
      separatorBuilder: (ctx, i) => const SizedBox(height: 16),
      itemBuilder: (ctx, index) {
        if (index == 0) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Schedule',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: primaryTextColor,
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: colorPersianOrange.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(LucideIcons.plus, color: colorPersianOrange, size: 20),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => EditSlotDialog(
                      isDarkMode: isDarkMode,
                      onSave: (newSlot) {
                        provider.addSlot(newSlot);
                      },
                    ),
                  );
                },
              ),
            ],
          );
        }

        final slot = provider.slots[index - 1];
        return _SlotCard(
          slot: slot,
          isDarkMode: isDarkMode,
          provider: provider,
          onAddWallpaper: () => _showAssignWallpaperSheet(context, provider, slot),
        );
      },
    );
  }
}

class _SlotCard extends StatelessWidget {
  final TimeSlot slot;
  final bool isDarkMode;
  final AppProvider provider;
  final VoidCallback onAddWallpaper;

  const _SlotCard({
    required this.slot,
    required this.isDarkMode,
    required this.provider,
    required this.onAddWallpaper,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrentActive = slot.id == provider.activeSlotId;
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return Opacity(
      opacity: slot.isEnabled ? 1.0 : 0.45,
      child: GlassContainer(
        isDarkMode: isDarkMode,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          slot.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: primaryTextColor,
                          ),
                        ),
                        if (isCurrentActive) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: colorPersianOrange.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Active',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: colorPersianOrange,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${slot.startTime} – ${slot.endTime} • ${slot.type.displayName}',
                      style: TextStyle(
                        fontSize: 13,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(LucideIcons.pencil, size: 16, color: secondaryTextColor),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => EditSlotDialog(
                            slot: slot,
                            isDarkMode: isDarkMode,
                            onSave: (updatedSlot) {
                              provider.updateSlot(updatedSlot);
                            },
                          ),
                        );
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.redAccent),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: isDarkMode ? const Color(0xFF0C252B) : Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            title: Text(
                              'Delete Period?',
                              style: TextStyle(
                                color: primaryTextColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                            content: Text(
                              'Are you sure you want to delete "${slot.name}"?',
                              style: TextStyle(color: secondaryTextColor, fontSize: 14),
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
                                child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                              ),
                            ],
                          ),
                        );
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),
                    const SizedBox(width: 4),
                    Switch(
                      value: slot.isEnabled,
                      onChanged: (_) {
                        HapticFeedback.lightImpact();
                        provider.toggleSlot(slot.id);
                      },
                      activeThumbColor: Colors.white,
                      activeTrackColor: colorPersianOrange,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Wallpapers Carousel or Empty Placeholder
            if (slot.wallpapers.isNotEmpty)
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: slot.wallpapers.length + 1,
                  separatorBuilder: (c, i) => const SizedBox(width: 12),
                  itemBuilder: (c, i) {
                    if (i == slot.wallpapers.length) {
                      return GestureDetector(
                        onTap: onAddWallpaper,
                        child: Container(
                          width: 78,
                          height: 140,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDarkMode ? borderDark : borderLight,
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Icon(LucideIcons.plus, size: 22, color: secondaryTextColor),
                          ),
                        ),
                      );
                    }

                    final wp = slot.wallpapers[i];
                    final isActiveWp = i == slot.activeWallpaperIndex;

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        provider.setActiveWallpaperForSlot(slot.id, i);
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 78,
                            height: 140,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isActiveWp ? colorPersianOrange : (isDarkMode ? borderDark : borderLight),
                                width: isActiveWp ? 2.5 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: wp.url.startsWith('http')
                                ? Image.network(
                                    wp.url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Icon(LucideIcons.imageOff, color: secondaryTextColor),
                                    ),
                                  )
                                : Image.file(
                                    File(wp.url),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Center(
                                      child: Icon(LucideIcons.imageOff, color: secondaryTextColor),
                                    ),
                                  ),
                          ),
                          if (isActiveWp)
                            Positioned(
                              bottom: 6,
                              left: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                decoration: BoxDecoration(
                                  color: colorPersianOrange,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Current',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            top: -6,
                            right: -6,
                            child: GestureDetector(
                              onTap: () => provider.removeWallpaperFromSlot(wp.id, slot.id),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.redAccent,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  LucideIcons.x,
                                  size: 11,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              )
            else
              GestureDetector(
                onTap: onAddWallpaper,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isDarkMode ? borderDark : borderLight,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    color: isDarkMode
                        ? Colors.white.withValues(alpha: 0.02)
                        : Colors.black.withValues(alpha: 0.02),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.plus,
                        size: 18,
                        color: colorPersianOrange,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Add wallpapers for this period',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primaryTextColor,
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

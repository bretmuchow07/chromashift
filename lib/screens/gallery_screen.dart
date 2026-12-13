import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../models/types.dart';
import '../constants.dart';
import '../services/wallpaper_file_service.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  Future<void> _pickImage(BuildContext context, AppProvider provider) async {
    HapticFeedback.lightImpact();
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.single;
        final path = file.path;
        final name = file.name;

        if (path != null) {
          final persistedPath = await WallpaperFileService.persistPickedImage(
            sourcePath: path,
            fileName: name,
          );
          final newWp = Wallpaper(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            url: persistedPath,
            name: name,
          );
          provider.addUploadedWallpaper(newWp);
          HapticFeedback.mediumImpact();

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(LucideIcons.checkCircle, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Saved "$name" to private sandbox')),
                  ],
                ),
                backgroundColor: colorPersianOrange,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open image: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showAssignToSlotSheet(
    BuildContext context,
    AppProvider provider,
    Wallpaper wallpaper,
  ) {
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
                      'Assign to Period',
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
                Text(
                  'Select which period will display "${wallpaper.name}"',
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: provider.slots.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (c, idx) {
                      final slot = provider.slots[idx];
                      final isAssigned = slot.wallpapers.any((w) => w.id == wallpaper.id);
                      final isActiveSlot = slot.id == provider.activeSlotId;

                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isAssigned
                                ? colorPersianOrange
                                : (isDarkMode ? borderDark : borderLight),
                          ),
                        ),
                        tileColor: isAssigned
                            ? colorPersianOrange.withValues(alpha: 0.1)
                            : (isDarkMode ? const Color(0xFF071B20) : const Color(0xFFF8FAFC)),
                        leading: Icon(
                          (slot.type == TimePeriodType.evening || slot.type == TimePeriodType.night)
                              ? LucideIcons.moon
                              : LucideIcons.sun,
                          color: colorPersianOrange,
                          size: 20,
                        ),
                        title: Row(
                          children: [
                            Text(
                              slot.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: primaryTextColor,
                              ),
                            ),
                            if (isActiveSlot) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: colorPersianOrange.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Current',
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
                        subtitle: Text(
                          '${slot.startTime} – ${slot.endTime} • ${slot.wallpapers.length} wallpapers',
                          style: TextStyle(
                            fontSize: 12,
                            color: secondaryTextColor,
                          ),
                        ),
                        trailing: Icon(
                          isAssigned ? LucideIcons.checkCircle : LucideIcons.plusCircle,
                          color: isAssigned ? colorPersianOrange : secondaryTextColor,
                          size: 20,
                        ),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          provider.assignWallpaperToSlot(wallpaper, slot.id);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Assigned "${wallpaper.name}" to ${slot.name}'),
                              backgroundColor: colorPersianOrange,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, AppProvider provider, Wallpaper wallpaper) {
    HapticFeedback.lightImpact();
    final isDarkMode = provider.darkMode;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF0C252B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Wallpaper?',
          style: TextStyle(
            color: isDarkMode ? textPrimaryDark : textPrimaryLight,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        content: Text(
          'This will remove "${wallpaper.name}" from your collection and permanently delete its cached file from private sandbox storage.',
          style: TextStyle(
            color: isDarkMode ? textSecondaryDark : textSecondaryLight,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              provider.removeUploadedWallpaper(wallpaper.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Deleted "${wallpaper.name}"'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getAssignedSlotNames(AppProvider provider, String wallpaperId) {
    final names = <String>[];
    for (final slot in provider.slots) {
      if (slot.wallpapers.any((w) => w.id == wallpaperId)) {
        names.add(slot.name);
      }
    }
    return names;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 84),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Wallpapers',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: primaryTextColor,
                ),
              ),
              // Sandbox Storage Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorPersianOrange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorPersianOrange.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.shieldCheck, size: 14, color: colorPersianOrange),
                    const SizedBox(width: 6),
                    Text(
                      '${WallpaperFileService.formatBytes(provider.storageBytes)} Sandbox',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: colorPersianOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Import Tap Card
          GestureDetector(
            onTap: () => _pickImage(context, provider),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
              decoration: BoxDecoration(
                border: Border.all(
                  color: colorPersianOrange.withValues(alpha: 0.35),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(20),
                color: isDarkMode
                    ? colorPersianOrange.withValues(alpha: 0.05)
                    : colorPersianOrange.withValues(alpha: 0.04),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorPersianOrange.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.plus,
                      size: 24,
                      color: colorPersianOrange,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Import from Device',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Photos are saved securely inside the app sandbox with zero external permissions',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Grid or Empty State
          if (provider.uploadedWallpapers.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(
                    LucideIcons.image,
                    size: 40,
                    color: secondaryTextColor,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No wallpapers imported yet',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Import pictures above to assign distinct wallpapers to each time of day.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Text(
              'Collection (${provider.uploadedWallpapers.length})',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: primaryTextColor,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 9 / 14,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: provider.uploadedWallpapers.length,
              itemBuilder: (ctx, index) {
                final wp = provider.uploadedWallpapers[index];
                final assignedSlots = _getAssignedSlotNames(provider, wp.id);

                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDarkMode ? borderDark : borderLight,
                      width: 1,
                    ),
                    color: isDarkMode ? const Color(0xFF041216) : const Color(0xFFF1F5F9),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      wp.url.startsWith('http')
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

                      // Assigned Slots Badge at Top
                      Positioned(
                        top: 8,
                        left: 8,
                        right: 8,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: assignedSlots.isNotEmpty
                                    ? colorPersianOrange.withValues(alpha: 0.9)
                                    : Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                assignedSlots.isNotEmpty
                                    ? assignedSlots.join(', ')
                                    : 'Unassigned',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Bottom Overlay Controls
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.88),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                wp.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _showAssignToSlotSheet(context, provider, wp),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        decoration: BoxDecoration(
                                          color: colorPersianOrange,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text(
                                          'Assign',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => _confirmDelete(context, provider, wp),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        LucideIcons.trash2,
                                        size: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

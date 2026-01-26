import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../models/types.dart';
import '../widgets/glass_container.dart';
import '../constants.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  Future<void> _pickImage(BuildContext context, AppProvider provider) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null) {
      String? path = result.files.single.path;
      String name = result.files.single.name;

      if (path != null) {
        final newWp = Wallpaper(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          url: path,
          name: name,
        );
        provider.addUploadedWallpaper(newWp);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 10, bottom: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The Vault',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : colorGunmetal,
            ),
          ),
          const SizedBox(height: 24),

          // Upload Area
          GestureDetector(
            onTap: () => _pickImage(context, provider),
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color:
                      isDarkMode
                          ? colorPersianOrange.withValues(alpha: 0.3)
                          : colorPersianOrange.withValues(alpha: 0.5),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(40),
                color:
                    isDarkMode
                        ? colorPersianOrange.withValues(alpha: 0.05)
                        : colorPersianOrange.withValues(alpha: 0.1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorPersianOrange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: colorPersianOrange.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Icon(
                      LucideIcons.upload,
                      size: 36,
                      color: colorPersianOrange,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Incorporate Imagery',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : colorGunmetal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'LOCAL ASSET UPLOAD',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                      color:
                          isDarkMode
                              ? Colors.white.withValues(alpha: 0.4)
                              : colorCaribbeanCurrent,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 9 / 16,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemCount: provider.uploadedWallpapers.length,
            itemBuilder: (ctx, index) {
              final wp = provider.uploadedWallpapers[index];
              return GlassContainer(
                isDarkMode: isDarkMode,
                padding: EdgeInsets.zero,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    wp.url.startsWith('http')
                        ? Image.network(wp.url, fit: BoxFit.cover)
                        : Image.file(File(wp.url), fit: BoxFit.cover),

                    // Overlay actions (simplified)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.8),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () {
                                if (provider.activeSlotId != null) {
                                  provider.assignWallpaperToSlot(
                                    wp,
                                    provider.activeSlotId!,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Assigned to active slot"),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "No active slot to assign to",
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: colorPersianOrange,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  "ASSIGN",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap:
                                  () => provider.removeUploadedWallpaper(wp.id),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  "EXPUNGE",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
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
      ),
    );
  }
}

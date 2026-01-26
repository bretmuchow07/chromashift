import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';
import '../screens/about_screen.dart';
import '../constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
            'System Config',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : colorGunmetal,
            ),
          ),
          const SizedBox(height: 24),

          GlassContainer(
            isDarkMode: isDarkMode,
            child: Column(
              children: [
                _SettingsToggle(
                  icon: LucideIcons.bell,
                  title: 'Adaptive Alerts',
                  subtitle: 'Sync Notifications',
                  value: true,
                  onChanged: (v) {},
                  isDarkMode: isDarkMode,
                ),
                const SizedBox(height: 24),
                _SettingsToggle(
                  icon: LucideIcons.sparkles,
                  title: 'Neural Smoothing',
                  subtitle: 'High Quality Transitions',
                  value: false,
                  onChanged: (v) {},
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          GlassContainer(
            isDarkMode: isDarkMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CONFIGURATION PROFILES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: colorPersianOrange,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color:
                        isDarkMode
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color:
                          isDarkMode
                              ? colorCaribbeanCurrent.withValues(alpha: 0.2)
                              : colorPersianOrange.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Zen Workspace',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : colorGunmetal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'LAST ACTIVE 2h AGO',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color:
                                  isDarkMode
                                      ? Colors.white.withValues(alpha: 0.4)
                                      : colorCaribbeanCurrent,
                            ),
                          ),
                        ],
                      ),
                      const Icon(
                        LucideIcons.chevronRight,
                        color: colorCaribbeanCurrent,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: colorPersianOrange,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Text(
                    "CHECKPOINT CURRENT STATE",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          GlassContainer(
            isDarkMode: isDarkMode,
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.white.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDarkMode
                        ? colorCaribbeanCurrent.withValues(alpha: 0.2)
                        : colorPersianOrange.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'About ChromaShift',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : colorGunmetal,
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      color: colorCaribbeanCurrent,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 40),

          Center(
            child: Text(
              'ChromaShift v1.1.0 • Ethereal Edition',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 3.0,
                color:
                    isDarkMode
                        ? colorCaribbeanCurrent.withValues(alpha: 0.6)
                        : colorBrown.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDarkMode;

  const _SettingsToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    // Determine colors based on active/inactive logic or keeping static for UI demo
    // The previous React app had static "checked" states for UI

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    isDarkMode
                        ? colorPersianOrange.withValues(alpha: 0.1)
                        : colorPersianOrange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isDarkMode
                          ? colorPersianOrange.withValues(alpha: 0.2)
                          : colorPersianOrange.withValues(alpha: 0.4),
                ),
              ),
              child: Icon(icon, color: colorPersianOrange, size: 22),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : colorGunmetal,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color:
                        isDarkMode
                            ? Colors.white.withValues(alpha: 0.5)
                            : colorCaribbeanCurrent,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),

        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white,
          activeTrackColor: colorPersianOrange,
          inactiveThumbColor: Colors.white.withValues(alpha: 0.3),
        ),
      ],
    );
  }
}

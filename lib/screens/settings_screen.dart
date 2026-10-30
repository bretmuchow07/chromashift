import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';
import '../screens/about_screen.dart';
import '../services/background_scheduler.dart';
import '../constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
          Text(
            'Settings',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: primaryTextColor,
            ),
          ),
          const SizedBox(height: 16),

          // Core Preferences Card
          GlassContainer(
            isDarkMode: isDarkMode,
            child: Column(
              children: [
                _SettingsToggle(
                  icon: LucideIcons.clock,
                  title: 'Schedule Active',
                  subtitle: 'Automatically switch wallpapers based on the current period',
                  value: provider.isSchedulingEnabled,
                  onChanged: (v) => provider.toggleScheduling(),
                  isDarkMode: isDarkMode,
                ),
                Divider(
                  height: 28,
                  thickness: 1,
                  color: isDarkMode ? borderDark : borderLight,
                ),
                _SettingsToggle(
                  icon: LucideIcons.bell,
                  title: 'Handoff Notifications',
                  subtitle: 'Show feedback when wallpaper transitions to a new period',
                  value: provider.adaptiveAlerts,
                  onChanged: (v) => provider.toggleAdaptiveAlerts(),
                  isDarkMode: isDarkMode,
                ),
                Divider(
                  height: 28,
                  thickness: 1,
                  color: isDarkMode ? borderDark : borderLight,
                ),
                _SettingsToggle(
                  icon: isDarkMode ? LucideIcons.moon : LucideIcons.sun,
                  title: 'Dark Theme',
                  subtitle: 'Use deep dark palette across the interface',
                  value: isDarkMode,
                  onChanged: (v) => provider.toggleDarkMode(),
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Controls',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: primaryTextColor,
            ),
          ),
          const SizedBox(height: 10),

          // Actions Card
          GlassContainer(
            isDarkMode: isDarkMode,
            child: Column(
              children: [
                // Force Apply Wallpaper
                _ActionTile(
                  icon: LucideIcons.refreshCw,
                  title: 'Re-apply Current Wallpaper',
                  subtitle: 'Push the active wallpaper to device home screen now',
                  onTap: () async {
                    if (provider.currentWallpaper == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No wallpaper assigned to current active slot.'),
                        ),
                      );
                      return;
                    }
                    await provider.forceApplyCurrentWallpaper();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Applied active wallpaper to home screen'),
                          backgroundColor: colorPersianOrange,
                        ),
                      );
                    }
                  },
                  isDarkMode: isDarkMode,
                ),

                Divider(
                  height: 20,
                  thickness: 1,
                  color: isDarkMode ? borderDark : borderLight,
                ),

                // Sync Alarms
                _ActionTile(
                  icon: LucideIcons.alarmClock,
                  title: 'Sync Background Alarms',
                  subtitle: 'Ensure Android AlarmManager has scheduled the next transition',
                  onTap: () async {
                    await BackgroundScheduler.syncSchedule();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Background alarms synchronized with system'),
                          backgroundColor: colorPersianOrange,
                        ),
                      );
                    }
                  },
                  isDarkMode: isDarkMode,
                ),

                Divider(
                  height: 20,
                  thickness: 1,
                  color: isDarkMode ? borderDark : borderLight,
                ),

                // Reset Schedule
                _ActionTile(
                  icon: LucideIcons.rotateCcw,
                  title: 'Restore Default Schedule',
                  subtitle: 'Reset periods to standard Dawn, Morning, Afternoon, Evening, Night',
                  isDestructive: true,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: isDarkMode ? const Color(0xFF0C252B) : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: Text(
                          'Restore Default Periods?',
                          style: TextStyle(
                            color: primaryTextColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        content: Text(
                          'This will replace your custom slots with the standard 5 periods (Dawn, Morning, Afternoon, Evening, Night).',
                          style: TextStyle(color: secondaryTextColor, fontSize: 14),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              provider.resetToDefaultSlots();
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Schedule restored to defaults'),
                                ),
                              );
                            },
                            child: const Text('Restore', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                  },
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // About Card
          GlassContainer(
            isDarkMode: isDarkMode,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDarkMode ? const Color(0xFF133842) : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          LucideIcons.info,
                          color: isDarkMode ? Colors.white70 : colorGunmetal,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'About ChromaShift',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: primaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: secondaryTextColor,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 36),

          Center(
            child: Text(
              'ChromaShift v1.0.0',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: secondaryTextColor,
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
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colorPersianOrange.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: colorPersianOrange, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: primaryTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white,
          activeTrackColor: colorPersianOrange,
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDarkMode;
  final bool isDestructive;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.isDarkMode,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDestructive
                    ? Colors.redAccent.withValues(alpha: 0.12)
                    : (isDarkMode ? const Color(0xFF133842) : const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isDestructive ? Colors.redAccent : colorPersianOrange,
                size: 18,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? Colors.redAccent : primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 16,
              color: secondaryTextColor,
            ),
          ],
        ),
      ),
    );
  }
}

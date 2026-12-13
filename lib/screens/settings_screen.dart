import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_container.dart';
import '../screens/about_screen.dart';
import '../services/background_scheduler.dart';
import '../services/wallpaper_file_service.dart';
import '../constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showBatteryOptimizationDialog(BuildContext context, bool isDarkMode) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF0C252B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(LucideIcons.batteryCharging, color: colorPersianOrange, size: 22),
            const SizedBox(width: 10),
            Text(
              'Battery Optimization',
              style: TextStyle(
                color: isDarkMode ? textPrimaryDark : textPrimaryLight,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ChromaShift uses battery-friendly Doze alarms to change your wallpaper without running constant background services.',
              style: TextStyle(
                color: isDarkMode ? textSecondaryDark : textSecondaryLight,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Aggressive battery-saving features (common on Samsung, Xiaomi, OnePlus, and Huawei devices) may delay wallpaper handoffs. To ensure transitions occur punctually:',
              style: TextStyle(
                color: isDarkMode ? textSecondaryDark : textSecondaryLight,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF071B20) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Android Settings → Apps → ChromaShift → Battery → Set to "Unrestricted"',
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : textPrimaryLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got It', style: TextStyle(color: colorPersianOrange, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;
    final nextTransition = provider.nextTransition;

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
                  subtitle: 'Automatically switch wallpapers based on current diurnal period',
                  value: provider.isSchedulingEnabled,
                  onChanged: (v) {
                    HapticFeedback.lightImpact();
                    provider.toggleScheduling();
                  },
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
                  subtitle: 'Display system feedback when a wallpaper transition succeeds',
                  value: provider.adaptiveAlerts,
                  onChanged: (v) {
                    HapticFeedback.lightImpact();
                    provider.toggleAdaptiveAlerts();
                  },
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
                  subtitle: 'Use deep obsidian teal theme across all screens',
                  value: isDarkMode,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    provider.toggleDarkMode();
                  },
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // System Health & Diagnostics Header
          Text(
            'System & Privacy Status',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: primaryTextColor,
            ),
          ),
          const SizedBox(height: 10),

          // System Diagnostics Card
          GlassContainer(
            isDarkMode: isDarkMode,
            child: Column(
              children: [
                // Scheduler Status Tile
                _InfoTile(
                  icon: LucideIcons.activity,
                  title: 'Background Scheduler',
                  subtitle: provider.isSchedulingEnabled
                      ? (nextTransition != null
                          ? 'Active • Next handoff at ${nextTransition.slot.startTime} (${nextTransition.slot.name})'
                          : 'Active • Waiting for schedule')
                      : 'Scheduler is currently paused',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: provider.isSchedulingEnabled
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      provider.isSchedulingEnabled ? 'Healthy' : 'Paused',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: provider.isSchedulingEnabled ? const Color(0xFF10B981) : secondaryTextColor,
                      ),
                    ),
                  ),
                  isDarkMode: isDarkMode,
                ),

                Divider(height: 20, thickness: 1, color: isDarkMode ? borderDark : borderLight),

                // Battery Optimization Tile
                if (!kIsWeb && Platform.isAndroid) ...[
                  _ActionTile(
                    icon: LucideIcons.batteryCharging,
                    title: 'Battery Optimization',
                    subtitle: 'Ensure timely wallpaper handoffs by allowing background activity',
                    onTap: () => _showBatteryOptimizationDialog(context, isDarkMode),
                    isDarkMode: isDarkMode,
                  ),
                  Divider(height: 20, thickness: 1, color: isDarkMode ? borderDark : borderLight),
                ],

                // Sandbox Storage Footprint Tile
                _InfoTile(
                  icon: LucideIcons.shieldCheck,
                  title: 'Private Sandbox Storage',
                  subtitle: '${provider.uploadedWallpapers.length} wallpapers (${WallpaperFileService.formatBytes(provider.storageBytes)}) isolated in app storage',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorPersianOrange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Zero Permissions',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: colorPersianOrange,
                      ),
                    ),
                  ),
                  isDarkMode: isDarkMode,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Controls Header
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
                    HapticFeedback.lightImpact();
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
                    HapticFeedback.lightImpact();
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
                    HapticFeedback.selectionClick();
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
                              HapticFeedback.mediumImpact();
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
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              },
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
              'ChromaShift v1.0.0 • Private & Secure',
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

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final bool isDarkMode;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorPersianOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: colorPersianOrange,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: primaryTextColor,
                        ),
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: secondaryTextColor,
                    height: 1.3,
                  ),
                ),
              ],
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
            color: isDarkMode ? const Color(0xFF133842) : const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 20,
            color: isDarkMode ? Colors.white70 : colorGunmetal,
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
          activeThumbColor: Colors.white,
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
                size: 20,
                color: isDestructive ? Colors.redAccent : (isDarkMode ? Colors.white70 : colorGunmetal),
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
                      fontSize: 15,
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
              size: 18,
              color: secondaryTextColor,
            ),
          ],
        ),
      ),
    );
  }
}

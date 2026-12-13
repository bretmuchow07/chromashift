import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'providers/app_provider.dart';
import 'screens/home_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/settings_screen.dart';
import 'constants.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChromaShiftApp());
}

class ChromaShiftApp extends StatelessWidget {
  const ChromaShiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final isDark = provider.darkMode;
          return MaterialApp(
            title: 'ChromaShift',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: isDark ? Brightness.dark : Brightness.light,
              colorScheme: ColorScheme.fromSeed(
                seedColor: colorPersianOrange,
                brightness: isDark ? Brightness.dark : Brightness.light,
                surface: isDark ? colorSurfaceDark : colorSurfaceLight,
              ),
              scaffoldBackgroundColor: isDark ? colorGunmetal : const Color(0xFFF8FAFC),
              fontFamily: 'Roboto',
            ),
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    ScheduleScreen(),
    GalleryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;
    final wallpaper = provider.currentWallpaper;

    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Background Atmosphere
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: isDarkMode ? colorGunmetal : const Color(0xFFF8FAFC),
              image: wallpaper != null
                  ? DecorationImage(
                      image: (wallpaper.url.startsWith('http://') ||
                              wallpaper.url.startsWith('https://'))
                          ? NetworkImage(wallpaper.url)
                          : FileImage(File(wallpaper.url)) as ImageProvider,
                      fit: BoxFit.cover,
                      onError: (exception, stackTrace) {
                        debugPrint("ChromaShift: Error loading background image: $exception");
                      },
                      colorFilter: isDarkMode
                          ? ColorFilter.mode(
                              Colors.black.withValues(alpha: 0.8),
                              BlendMode.darken,
                            )
                          : ColorFilter.mode(
                              Colors.white.withValues(alpha: 0.88),
                              BlendMode.lighten,
                            ),
                    )
                  : null,
              gradient: wallpaper == null
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: isDarkMode
                          ? [
                              const Color(0xFF041216),
                              const Color(0xFF071B20),
                            ]
                          : [
                              const Color(0xFFF8FAFC),
                              const Color(0xFFEDF2F7),
                            ],
                    )
                  : null,
            ),
          ),

          // Content
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/images/logo2.png',
                            height: 28,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Text(
                              'ChromaShift',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: primaryTextColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatTime(provider.currentTime),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _HeaderAction(
                            icon: LucideIcons.clock,
                            isActive: provider.isSchedulingEnabled,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              provider.toggleScheduling();
                            },
                            isDarkMode: isDarkMode,
                            tooltip: provider.isSchedulingEnabled
                                ? 'Scheduling is Active'
                                : 'Scheduling is Paused',
                          ),
                          const SizedBox(width: 8),
                          _HeaderAction(
                            icon: isDarkMode ? LucideIcons.sun : LucideIcons.moon,
                            isActive: false,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              provider.toggleDarkMode();
                            },
                            isDarkMode: isDarkMode,
                            tooltip: isDarkMode ? 'Switch to Light' : 'Switch to Dark',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Screen Content
                Expanded(child: _screens[_currentIndex]),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildNavBar(isDarkMode),
    );
  }

  String _formatTime(DateTime time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}";
  }

  Widget _buildNavBar(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF0C252B).withValues(alpha: 0.95)
            : Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDarkMode ? borderDark : borderLight,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkMode ? 0.3 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBarItem(
            icon: LucideIcons.home,
            label: "Home",
            isSelected: _currentIndex == 0,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = 0);
            },
            isDarkMode: isDarkMode,
          ),
          _NavBarItem(
            icon: LucideIcons.layers,
            label: "Schedule",
            isSelected: _currentIndex == 1,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = 1);
            },
            isDarkMode: isDarkMode,
          ),
          _NavBarItem(
            icon: LucideIcons.image,
            label: "Wallpapers",
            isSelected: _currentIndex == 2,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = 2);
            },
            isDarkMode: isDarkMode,
          ),
          _NavBarItem(
            icon: LucideIcons.settings,
            label: "Settings",
            isSelected: _currentIndex == 3,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = 3);
            },
            isDarkMode: isDarkMode,
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDarkMode;
  final String? tooltip;

  const _HeaderAction({
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.isDarkMode,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isActive
              ? colorPersianOrange.withValues(alpha: 0.15)
              : (isDarkMode ? const Color(0xFF133842) : const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? colorPersianOrange : Colors.transparent,
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isActive ? colorPersianOrange : secondaryTextColor,
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDarkMode;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = colorPersianOrange;
    final inactiveColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? activeColor : inactiveColor,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? activeColor : inactiveColor,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

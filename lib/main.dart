import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'screens/home_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/settings_screen.dart';
import 'constants.dart';
import 'package:lucide_icons/lucide_icons.dart';

void main() {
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
          return MaterialApp(
            title: 'ChromaShift',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: colorPersianOrange,
                brightness:
                    provider.darkMode ? Brightness.dark : Brightness.light,
              ),
              scaffoldBackgroundColor:
                  provider.darkMode ? colorGunmetal : const Color(0xFFF9FAFB),
              fontFamily: 'Roboto', // Default fallback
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

  final List<Widget> _screens = [
    const HomeScreen(),
    const ScheduleScreen(),
    const GalleryScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isDarkMode = provider.darkMode;

    // Safety check for index
    final wallpaper = provider.currentWallpaper;

    return Scaffold(
      extendBody: true, // For transparency behind navbar if needed
      body: Stack(
        children: [
          // Background Wallpaper or Gradient
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: isDarkMode ? colorGunmetal : const Color(0xFFF9FAFB),
              image:
                  wallpaper != null
                      ? DecorationImage(
                        image:
                            wallpaper.url.startsWith('http') ||
                                    wallpaper.url.startsWith('https')
                                ? NetworkImage(wallpaper.url)
                                : FileImage(File(wallpaper.url))
                                    as ImageProvider,
                        fit: BoxFit.cover,
                        colorFilter:
                            isDarkMode
                                ? ColorFilter.mode(
                                  Colors.black.withValues(alpha: 0.7),
                                  BlendMode.darken,
                                )
                                : ColorFilter.mode(
                                  Colors.white.withValues(alpha: 0.3),
                                  BlendMode.lighten,
                                ),
                      )
                      : null,
              gradient:
                  wallpaper == null
                      ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors:
                            isDarkMode
                                ? [
                                  const Color(0xFF01242D),
                                  const Color(0xFF2F1D15),
                                ]
                                : [
                                  const Color(0xFFF9FAFB),
                                  const Color(
                                    0xFFE29860,
                                  ).withValues(alpha: 0.2),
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
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/images/logo2.png',
                            height: 32,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatTime(provider.currentTime),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color:
                                  isDarkMode
                                      ? Colors.white.withValues(alpha: 0.6)
                                      : colorCaribbeanCurrent,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _IconButton(
                            icon: LucideIcons.clock,
                            isActive: provider.isSchedulingEnabled,
                            onTap: provider.toggleScheduling,
                            isDarkMode: isDarkMode,
                            activeColor: colorPersianOrange,
                          ),
                          const SizedBox(width: 12),
                          _IconButton(
                            icon:
                                isDarkMode ? LucideIcons.sun : LucideIcons.moon,
                            isActive: false, // Just a toggle
                            onTap: provider.toggleDarkMode,
                            isDarkMode: isDarkMode,
                            activeColor: colorCaribbeanCurrent,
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
    // HH:mm format
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}";
  }

  Widget _buildNavBar(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 12,
      ), // Increased horizontal padding
      decoration: BoxDecoration(
        color:
            isDarkMode
                ? colorGunmetal.withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color:
              isDarkMode
                  ? colorCaribbeanCurrent.withValues(alpha: 0.3)
                  : colorPersianOrange.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceEvenly, // Changed to spaceEvenly to prevent clipping
            children: [
              _NavBarItem(
                icon: LucideIcons.home,
                label: "Home",
                isSelected: _currentIndex == 0,
                onTap: () => setState(() => _currentIndex = 0),
                isDarkMode: isDarkMode,
              ),
              _NavBarItem(
                icon: LucideIcons.layers,
                label: "Schedule",
                isSelected: _currentIndex == 1,
                onTap: () => setState(() => _currentIndex = 1),
                isDarkMode: isDarkMode,
              ),
              _NavBarItem(
                icon: LucideIcons.image,
                label: "Wallpapers",
                isSelected: _currentIndex == 2,
                onTap: () => setState(() => _currentIndex = 2),
                isDarkMode: isDarkMode,
              ),
              _NavBarItem(
                icon: LucideIcons.settings,
                label: "Settings",
                isSelected: _currentIndex == 3,
                onTap: () => setState(() => _currentIndex = 3),
                isDarkMode: isDarkMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDarkMode;
  final Color activeColor;

  const _IconButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.isDarkMode,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color:
              isActive
                  ? activeColor.withValues(alpha: 0.2)
                  : isDarkMode
                  ? Colors.white.withValues(alpha: 0.1)
                  : const Color(0xFF3E6B75).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isActive
                    ? activeColor.withValues(alpha: 0.5)
                    : Colors.transparent,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color:
              isActive
                  ? activeColor
                  : isDarkMode
                  ? Colors.white.withValues(alpha: 0.8)
                  : const Color(0xFF3E6B75),
        ),
      ),
    );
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
    final color =
        isSelected
            ? colorPersianOrange
            : isDarkMode
            ? Colors.white.withValues(
              alpha: 0.6,
            ) // Increased opacity for better visibility
            : const Color(0xFF3E6B75); // Removed alpha for clearer contrast

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: isSelected ? 26 : 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight:
                    isSelected
                        ? FontWeight.w900
                        : FontWeight.w600, // Adjusted weights
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : colorGunmetal;
    final mutedTextColor =
        isDarkMode
            ? Colors.white.withValues(alpha: 0.7)
            : colorCaribbeanCurrent;

    return Scaffold(
      backgroundColor: isDarkMode ? colorGunmetal : const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDarkMode ? Colors.white : colorGunmetal,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            Image.asset(
              'assets/images/logo2.png', // Keeping existing logo
              height: 80,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            Text(
              'ChromaShift is an intelligent wallpaper scheduler that automatically adapts your device\'s appearance to match your daily rhythm. Wake up to energizing morning scenes, focus with calming afternoon backdrops, and wind down with serene evening imagery—all without lifting a finger.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: textColor, height: 1.5),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('How It Works', isDarkMode),
            const SizedBox(height: 12),
            Text(
              'Simply assign your favorite wallpapers to different times of day. ChromaShift seamlessly transitions between them, creating a dynamic visual experience that flows with your schedule. Whether you prefer nature at dawn, minimalist designs during work hours, or vibrant art in the evening, your device becomes a canvas that evolves from sunrise to sunset.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: mutedTextColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Key Features', isDarkMode),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color:
                    isDarkMode
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color:
                      isDarkMode
                          ? colorCaribbeanCurrent.withValues(alpha: 0.2)
                          : colorPersianOrange.withValues(alpha: 0.2),
                ),
                boxShadow: [
                  if (!isDarkMode)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                ],
              ),
              child: Column(
                children: [
                  _buildFeatureItem(
                    'Automatic wallpaper switching based on time of day',
                    isDarkMode,
                  ),
                  _buildFeatureItem(
                    'Customizable time slots for morning, afternoon, evening, and night',
                    isDarkMode,
                  ),
                  _buildFeatureItem(
                    'Support for multiple wallpapers per time period with rotation',
                    isDarkMode,
                  ),
                  _buildFeatureItem(
                    'Weekend vs. weekday scheduling options',
                    isDarkMode,
                  ),
                  _buildFeatureItem(
                    'Preview your daily wallpaper timeline',
                    isDarkMode,
                  ),
                  _buildFeatureItem(
                    'Silent background operation with minimal battery impact',
                    isDarkMode,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('Why ChromaShift?', isDarkMode),
            const SizedBox(height: 12),
            Text(
              'Your environment influences your mood and productivity. ChromaShift brings that same dynamic energy to your digital space, making your device feel fresh and intentional throughout every moment of your day.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: mutedTextColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 48),
            Text(
              'Version 1.0',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Developed with ❤️ for those who appreciate the details',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: mutedTextColor.withValues(alpha: 0.7),
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDarkMode) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w900,
        color: colorPersianOrange,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildFeatureItem(String text, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '•',
            style: TextStyle(
              color: colorPersianOrange,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color:
                    isDarkMode
                        ? Colors.white.withValues(alpha: 0.9)
                        : colorGunmetal,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

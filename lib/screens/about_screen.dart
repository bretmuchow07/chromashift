import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../constants.dart';
import '../widgets/glass_container.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDarkMode ? textPrimaryDark : textPrimaryLight;
    final secondaryTextColor = isDarkMode ? textSecondaryDark : textSecondaryLight;

    return Scaffold(
      backgroundColor: isDarkMode ? colorGunmetal : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            LucideIcons.arrowLeft,
            color: primaryTextColor,
            size: 20,
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'About ChromaShift',
          style: TextStyle(
            color: primaryTextColor,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 12),

            // Hero Brand Presentation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorPersianOrange.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/images/logo2.png',
                height: 56,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  LucideIcons.sparkles,
                  color: colorPersianOrange,
                  size: 48,
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Your screen, naturally in tune with your day.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: primaryTextColor,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'ChromaShift gently changes your phone background as time passes, bringing a fresh, calm look that matches morning light, afternoon energy, and evening rest.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: secondaryTextColor,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 28),

            // How It Works Card
            GlassContainer(
              isDarkMode: isDarkMode,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorPersianOrange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(LucideIcons.sunMedium, color: colorPersianOrange, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'How It Works',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: primaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _buildStepRow(
                    stepNumber: '1',
                    title: 'Pick your daily times',
                    description: 'Set your hours for morning, afternoon, evening, and night.',
                    isDarkMode: isDarkMode,
                    primary: primaryTextColor,
                    secondary: secondaryTextColor,
                  ),
                  _buildStepRow(
                    stepNumber: '2',
                    title: 'Choose favorite pictures',
                    description: 'Pick warm photos for dawn, bright views for day, and calming art for night.',
                    isDarkMode: isDarkMode,
                    primary: primaryTextColor,
                    secondary: secondaryTextColor,
                  ),
                  _buildStepRow(
                    stepNumber: '3',
                    title: 'Sit back and enjoy',
                    description: 'Your background updates smoothly on its own whenever a new period begins.',
                    isDarkMode: isDarkMode,
                    primary: primaryTextColor,
                    secondary: secondaryTextColor,
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Privacy & Simplicity Card
            GlassContainer(
              isDarkMode: isDarkMode,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(LucideIcons.shieldCheck, color: Color(0xFF10B981), size: 18),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Built to Respect You',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: primaryTextColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildSimplePill(
                    icon: LucideIcons.lock,
                    title: 'Completely private',
                    subtitle: 'Your photos stay right on your device. Nothing is sent to the internet.',
                    primary: primaryTextColor,
                    secondary: secondaryTextColor,
                  ),
                  const SizedBox(height: 14),
                  _buildSimplePill(
                    icon: LucideIcons.battery,
                    title: 'Easy on your battery',
                    subtitle: 'Sleeps quietly throughout the day and only wakes for a second to change your picture.',
                    primary: primaryTextColor,
                    secondary: secondaryTextColor,
                  ),
                  const SizedBox(height: 14),
                  _buildSimplePill(
                    icon: LucideIcons.folderCheck,
                    title: 'No extra permissions needed',
                    subtitle: 'Only accesses the individual photos you choose, keeping the rest of your files safe.',
                    primary: primaryTextColor,
                    secondary: secondaryTextColor,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Friendly Tip Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF142E35) : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDarkMode ? const Color(0xFF26505C) : const Color(0xFFBFDBFE),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colorPersianOrange.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.sparkles, color: colorPersianOrange, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Helpful tip for on-time changes',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: primaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Some phones try to save power by closing apps completely. If your picture changes late, tap Settings and allow ChromaShift to stay active in the background.',
                          style: TextStyle(
                            fontSize: 12,
                            color: secondaryTextColor,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Footer
            Center(
              child: Column(
                children: [
                  Text(
                    'ChromaShift 1.1.0',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Simple, calm, and private for everyday peace of mind',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepRow({
    required String stepNumber,
    required String title,
    required String description,
    required bool isDarkMode,
    required Color primary,
    required Color secondary,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorPersianOrange,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colorPersianOrange.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              stepNumber,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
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
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: secondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimplePill({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color primary,
    required Color secondary,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colorPersianOrange),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: secondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}


import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final bool isDarkMode;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const GlassContainer({
    super.key,
    required this.child,
    required this.isDarkMode,
    this.padding = const EdgeInsets.all(24),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: isDarkMode 
                  ? Colors.white.withOpacity(0.05) 
                  : Colors.white.withOpacity(0.6),
              border: Border.all(
                color: isDarkMode 
                    ? const Color(0xFF3E6B75).withOpacity(0.2) 
                    : const Color(0xFFE29860).withOpacity(0.2),
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                 BoxShadow(
                  color: isDarkMode ? Colors.black.withOpacity(0.1) : const Color(0xFFE29860).withOpacity(0.05),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ]
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

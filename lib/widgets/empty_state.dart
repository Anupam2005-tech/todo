import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary = isDark
        ? const Color(0xFF6B7280)
        : const Color(0xFF9CA3AF);
    final iconColor = isDark
        ? const Color(0xFF3F3F46)
        : const Color(0xFFD1D5DB);

    final primaryColor = Theme.of(context).colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Floating blurred glow icon container
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.1),
                    blurRadius: 40,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Icon(Icons.maps_ugc_rounded, size: 40, color: primaryColor.withValues(alpha: 0.8)),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .moveY(begin: -5, end: 5, duration: 2.seconds, curve: Curves.easeInOut),

            const SizedBox(height: 32),

            Text(
              'A blank canvas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: isDark ? const Color(0xFFF9FAFB) : const Color(0xFF0F172A),
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOutQuad),
            
            const SizedBox(height: 12),

            Text(
              'Tap the + button to capture your thoughts.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: textSecondary, height: 1.4),
            ).animate().fadeIn(delay: 200.ms, duration: 600.ms).slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOutQuad),
          ],
        ),
      ),
    );
  }
}

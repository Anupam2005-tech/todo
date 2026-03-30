import 'package:flutter/material.dart';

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

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Minimal checkmark icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_rounded, size: 36, color: iconColor),
            ),
            const SizedBox(height: 24),

            Text(
              'All clear',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? const Color(0xFFF9FAFB)
                    : const Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 8),

            Text(
              'Tap + to add your first todo',
              style: TextStyle(fontSize: 15, color: textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class ThemeToggle extends StatelessWidget {
  final VoidCallback onTap;
  final ThemeMode currentMode;

  const ThemeToggle({
    super.key,
    required this.onTap,
    required this.currentMode,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    IconData icon;
    String tooltip;
    switch (currentMode) {
      case ThemeMode.system:
        icon = Icons.brightness_auto_rounded;
        tooltip = 'System (tap for Light)';
        break;
      case ThemeMode.light:
        icon = Icons.light_mode_rounded;
        tooltip = 'Light (tap for Dark)';
        break;
      case ThemeMode.dark:
        icon = Icons.dark_mode_rounded;
        tooltip = 'Dark (tap for System)';
        break;
    }

    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) =>
            RotationTransition(turns: animation, child: child),
        child: Icon(
          icon,
          key: ValueKey(currentMode),
          size: 22,
          color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
        ),
      ),
    );
  }
}

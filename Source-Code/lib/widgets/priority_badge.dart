import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../theme/app_theme.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({
    super.key,
    required this.label,
    this.priority = SafetyPriority.normal,
  });

  final String label;
  final SafetyPriority priority;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final Color fg;
    final Color bg;
    switch (priority) {
      case SafetyPriority.critical:
        fg = isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson;
        bg = AppTheme.alertCrimson.withAlpha(isDark ? 48 : 26);
      case SafetyPriority.high:
        fg = isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);
        bg = AppTheme.warningAmber.withAlpha(isDark ? 48 : 30);
      case SafetyPriority.normal:
        fg = scheme.primary;
        bg = scheme.primaryContainer.withAlpha(isDark ? 120 : 180);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

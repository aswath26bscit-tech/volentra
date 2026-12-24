import 'package:flutter/material.dart';

import '../models/response_guide.dart';
import '../theme/app_theme.dart';

/// Shared visual styling helpers for emergency evacuation guides.
class GuideVisuals {
  const GuideVisuals._();

  static Color accentFor(GuideSeverity severity) {
    switch (severity) {
      case GuideSeverity.critical:
        return AppTheme.alertCrimson;
      case GuideSeverity.high:
        return AppTheme.warningAmber;
      case GuideSeverity.moderate:
        return AppTheme.seedPrimary;
    }
  }

  static Color badgeTextColor(GuideSeverity severity, {required bool isDark}) {
    switch (severity) {
      case GuideSeverity.critical:
        return isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson;
      case GuideSeverity.high:
        return isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);
      case GuideSeverity.moderate:
        return isDark ? const Color(0xFF5EEAD4) : AppTheme.seedPrimary;
    }
  }

  static IconData iconFor(String hazardType) {
    switch (hazardType.toLowerCase()) {
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'smoke':
        return Icons.cloud_outlined;
      case 'earthquake':
        return Icons.landscape_rounded;
      case 'medical':
        return Icons.medical_services_rounded;
      case 'mobility support':
        return Icons.accessible_forward_rounded;
      case 'power & security':
        return Icons.bolt_rounded;
      default:
        return Icons.health_and_safety_rounded;
    }
  }

  static String formatShortDate(DateTime dateTime) {
    final dt = dateTime.toLocal();
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day';
  }
}

/// Modern card representing one emergency evacuation guide.
class GuideCard extends StatelessWidget {
  const GuideCard({
    super.key,
    required this.guide,
    required this.onTap,
  });

  final ResponseGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = GuideVisuals.accentFor(guide.severity);
    final badgeFg = GuideVisuals.badgeTextColor(guide.severity, isDark: isDark);
    final icon = GuideVisuals.iconFor(guide.hazardType);
    final criticalCount = guide.steps.where((s) => s.isCritical).length;
    final isReviewed = guide.lastReviewedAt != null;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(width: 4, color: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: accent.withAlpha(isDark ? 44 : 22),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(icon, color: badgeFg, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    guide.hazardType.toUpperCase(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: badgeFg,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.5,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    guide.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withAlpha(isDark ? 48 : 24),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                guide.severity.label,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: badgeFg,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          guide.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  _MetaPill(
                                    icon: Icons.format_list_numbered_rounded,
                                    label: '${guide.steps.length} steps',
                                  ),
                                  if (criticalCount > 0)
                                    _MetaPill(
                                      icon: Icons.priority_high_rounded,
                                      label: '$criticalCount critical',
                                    ),
                                  if (isReviewed)
                                    _MetaPill(
                                      icon: Icons.check_circle_rounded,
                                      label:
                                          'Reviewed ${GuideVisuals.formatShortDate(guide.lastReviewedAt!)}',
                                      color: isDark
                                          ? const Color(0xFF86EFAC)
                                          : AppTheme.safeGreen,
                                      backgroundColor: AppTheme.safeGreen
                                          .withAlpha(isDark ? 44 : 22),
                                    ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    this.color,
    this.backgroundColor,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = color ?? scheme.onSurfaceVariant;
    final bg = backgroundColor ?? scheme.surfaceContainerHighest;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

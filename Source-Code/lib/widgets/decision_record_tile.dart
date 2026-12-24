import 'package:flutter/material.dart';

import '../models/decision_record.dart';
import '../theme/app_theme.dart';

class DecisionRecordTile extends StatelessWidget {
  const DecisionRecordTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.type,
    this.wasRecommended,
    this.timestampLabel,
    this.onTap,
  });

  factory DecisionRecordTile.fromRecord(
    DecisionRecord record, {
    Key? key,
    VoidCallback? onTap,
  }) {
    final dt = record.recordedAt.toLocal();
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return DecisionRecordTile(
      key: key,
      title: record.title,
      subtitle: record.selectedOption,
      type: record.type,
      wasRecommended: record.wasRecommended,
      timestampLabel: '${dt.year}-$month-$day $hour:$minute',
      onTap: onTap,
    );
  }

  final String title;
  final String subtitle;
  final DecisionType? type;
  final bool? wasRecommended;
  final String? timestampLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final recommended = wasRecommended ?? true;

    final IconData icon;
    final Color accent;
    switch (type) {
      case DecisionType.scenario:
        icon = recommended ? Icons.check_circle_outline : Icons.warning_amber_rounded;
        accent = recommended ? AppTheme.safeGreen : AppTheme.warningAmber;
      case DecisionType.guideReviewed:
        icon = Icons.menu_book_rounded;
        accent = scheme.primary;
      case DecisionType.checklistMilestone:
        icon = Icons.verified_outlined;
        accent = AppTheme.safeGreen;
      case null:
        icon = Icons.history_rounded;
        accent = scheme.primary;
    }

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: accent.withAlpha(32),
          child: Icon(icon, color: accent, size: 20),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Text(
          timestampLabel != null ? '$subtitle\n$timestampLabel' : subtitle,
        ),
        isThreeLine: timestampLabel != null,
      ),
    );
  }
}

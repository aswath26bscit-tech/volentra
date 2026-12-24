import 'package:flutter/material.dart';

import '../models/checklist_item.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/priority_badge.dart';
import 'evacuation_checklist_screen.dart';
import 'evacuation_prep_steps_screen.dart';
import 'exit_routes_screen.dart';

class PrepareScreen extends StatefulWidget {
  const PrepareScreen({super.key});

  @override
  State<PrepareScreen> createState() => _PrepareScreenState();
}

class _PrepareScreenState extends State<PrepareScreen> {
  ChecklistCategory? _selectedCategory;
  bool _pendingOnly = false;

  Future<void> _confirmReset() async {
    final controller = AppScope.of(context);
    if (controller.checklistCompletedCount == 0) {
      return;
    }

    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset checklist?'),
          content: const Text(
            'This clears all checked building safety items. Your saved decision milestones will remain in history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (shouldReset != true || !mounted) {
      return;
    }
    await controller.resetChecklist();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Building safety checklist reset.')),
    );
  }

  Future<void> _toggleItem(ChecklistItem item) async {
    final controller = AppScope.of(context);
    final beforeCritical = controller.checklistCriticalRemaining;
    final beforeCompleted = controller.checklistCompletedCount;
    final total = controller.checklistItems.length;

    await controller.toggleChecklistItem(item.id);
    if (!mounted) {
      return;
    }

    final afterCritical = controller.checklistCriticalRemaining;
    final afterCompleted = controller.checklistCompletedCount;

    if (beforeCompleted < total && afterCompleted == total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'All building safety checks complete! Milestone logged.',
          ),
        ),
      );
    } else if (beforeCritical > 0 && afterCritical == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'All critical safety items complete! Milestone logged.',
          ),
        ),
      );
    }
  }

  String _formatDate(DateTime dateTime) {
    final dt = dateTime.toLocal();
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final allItems = controller.checklistItems;
    final total = allItems.length;
    final completed = controller.checklistCompletedCount;
    final criticalRemaining = controller.checklistCriticalRemaining;
    final weightedPercent = (controller.checklistWeightedProgress * 100).round();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final filteredItems = allItems.where((item) {
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      if (_pendingOnly && item.isCompleted) {
        return false;
      }
      return true;
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prepare'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Reset checklist',
            onPressed: completed == 0 ? null : _confirmReset,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ChecklistHeroCard(
                  completed: completed,
                  total: total,
                  weightedPercent: weightedPercent,
                  criticalRemaining: criticalRemaining,
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: AppTheme.seedPrimary.withAlpha(isDark ? 42 : 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: AppTheme.seedPrimary.withAlpha(isDark ? 105 : 70),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ExitRoutesScreen(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppTheme.seedPrimary
                                  .withAlpha(isDark ? 64 : 28),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              Icons.map_outlined,
                              color: isDark
                                  ? const Color(0xFF5EEAD4)
                                  : AppTheme.seedPrimary,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Office Emergency Exit Routes',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Inspect Primary, Alternate, and Area of Refuge floor paths.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: scheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color:
                          scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
                    ),
                  ),
                  child: InkWell(
                    key: const Key('open_prep_steps_card'),
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EvacuationPrepStepsScreen(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0284C7)
                                  .withAlpha(isDark ? 52 : 22),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.stairs_rounded,
                              color: Color(0xFF0284C7),
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Evacuation Preparation Steps',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Follow the 5-phase ~15 min roadmap before an alarm sounds.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: AppTheme.alertCrimson.withAlpha(isDark ? 34 : 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: AppTheme.alertCrimson.withAlpha(isDark ? 95 : 55),
                    ),
                  ),
                  child: InkWell(
                    key: const Key('open_live_evac_checklist_card'),
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EvacuationChecklistScreen(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppTheme.alertCrimson
                                  .withAlpha(isDark ? 56 : 26),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              Icons.directions_run_rounded,
                              color: isDark
                                  ? const Color(0xFFFCA5A5)
                                  : AppTheme.alertCrimson,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Evacuation Checklist (Live Drill)',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${controller.evacCompletedCount}/${AppController.totalEvacuationSteps} steps checked · Timer & assembly check-in',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text('All ($completed/$total)'),
                          selected: _selectedCategory == null,
                          onSelected: (_) {
                            setState(() => _selectedCategory = null);
                          },
                        ),
                      ),
                      ...ChecklistCategory.values.map((category) {
                        final catItems = allItems
                            .where((item) => item.category == category)
                            .toList(growable: false);
                        final catDone =
                            catItems.where((item) => item.isCompleted).length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            key: Key('checklist_filter_${category.name}'),
                            label: Text(
                              '${category.label} ($catDone/${catItems.length})',
                            ),
                            selected: _selectedCategory == category,
                            onSelected: (_) {
                              setState(() => _selectedCategory = category);
                            },
                          ),
                        );
                      }),
                      FilterChip(
                        avatar: Icon(
                          _pendingOnly
                              ? Icons.filter_alt_rounded
                              : Icons.filter_alt_outlined,
                          size: 16,
                        ),
                        label: const Text('Pending only'),
                        selected: _pendingOnly,
                        onSelected: (selected) {
                          setState(() => _pendingOnly = selected);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (filteredItems.isEmpty)
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    color: scheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color:
                            scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: <Widget>[
                          const Icon(
                            Icons.task_alt_rounded,
                            size: 42,
                            color: AppTheme.safeGreen,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'All caught up in this view',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Every visible building safety item has been checked off.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.tonal(
                            onPressed: () {
                              setState(() {
                                _pendingOnly = false;
                                _selectedCategory = null;
                              });
                            },
                            child: const Text('Show all items'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filteredItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ChecklistItemCard(
                        item: item,
                        completedDateLabel: item.isCompleted &&
                                item.updatedAt != null
                            ? _formatDate(item.updatedAt!)
                            : null,
                        onToggle: () => _toggleItem(item),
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

class _ChecklistHeroCard extends StatelessWidget {
  const _ChecklistHeroCard({
    required this.completed,
    required this.total,
    required this.weightedPercent,
    required this.criticalRemaining,
  });

  final int completed;
  final int total;
  final int weightedPercent;
  final int criticalRemaining;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final progress = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const <Color>[
                  Color(0xFF0F2D33),
                  Color(0xFF134E4A),
                  Color(0xFF0F172A),
                ]
              : const <Color>[
                  AppTheme.seedPrimary,
                  Color(0xFF115E59),
                  Color(0xFF134E4A),
                ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: isDark
            ? Border.all(color: const Color(0xFF2DD4BF).withAlpha(55))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(28),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.checklist_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Preparation Checklist',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Building safety checks across routes, emergency kit, contacts, and roles.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withAlpha(220),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$weightedPercent%',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: Colors.white.withAlpha(46),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF5EEAD4),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: <Widget>[
              _HeroPill(
                icon: Icons.task_alt_rounded,
                label: '$completed/$total complete',
              ),
              _HeroPill(
                icon: criticalRemaining == 0
                    ? Icons.verified_rounded
                    : Icons.priority_high_rounded,
                label: criticalRemaining == 0
                    ? 'All critical done'
                    : '$criticalRemaining critical left',
                color: criticalRemaining == 0
                    ? const Color(0xFF86EFAC)
                    : const Color(0xFFFCD34D),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({
    required this.icon,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(24),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: tint),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: tint,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistItemCard extends StatelessWidget {
  const _ChecklistItemCard({
    required this.item,
    required this.onToggle,
    this.completedDateLabel,
  });

  final ChecklistItem item;
  final VoidCallback onToggle;
  final String? completedDateLabel;

  Color _accentFor(SafetyPriority priority) {
    switch (priority) {
      case SafetyPriority.critical:
        return AppTheme.alertCrimson;
      case SafetyPriority.high:
        return AppTheme.warningAmber;
      case SafetyPriority.normal:
        return AppTheme.seedPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent =
        item.isCompleted ? AppTheme.safeGreen : _accentFor(item.priority);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: item.isCompleted
              ? AppTheme.safeGreen.withAlpha(isDark ? 95 : 55)
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onToggle,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(width: 4, color: accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 12, 14, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Checkbox(
                          key: Key('checklist_toggle_${item.id}'),
                          value: item.isCompleted,
                          onChanged: (_) => onToggle(),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            decoration: item.isCompleted
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: item.isCompleted
                                                ? scheme.onSurfaceVariant
                                                : scheme.onSurface,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  PriorityBadge(
                                    label: item.priority.label,
                                    priority: item.priority,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.description,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.38,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      item.category.label,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  if (completedDateLabel != null)
                                    Text(
                                      'Checked $completedDateLabel',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: isDark
                                                ? const Color(0xFF86EFAC)
                                                : AppTheme.safeGreen,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                ],
                              ),
                            ],
                          ),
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

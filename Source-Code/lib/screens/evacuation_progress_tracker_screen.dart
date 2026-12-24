import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/employee_status.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'evacuation_checklist_screen.dart';
import 'evacuation_status_screen.dart';
import 'safety_training_screen.dart';

class EvacuationProgressTrackerScreen extends StatelessWidget {
  const EvacuationProgressTrackerScreen({super.key});

  static const List<_TrackerMilestone> _milestones = <_TrackerMilestone>[
    _TrackerMilestone(
      id: 'ms-alarm',
      order: 1,
      title: 'Alarm Verified & Alert Issued',
      detail:
          'Confirm evacuation signal is active and alert nearby workstations and meeting rooms.',
      icon: Icons.notifications_active_rounded,
      accent: AppTheme.alertCrimson,
    ),
    _TrackerMilestone(
      id: 'ms-sweep',
      order: 2,
      title: 'Floor Sweep Complete',
      detail:
          'Check offices, restrooms, and break areas so no occupant or visitor is left behind.',
      icon: Icons.search_rounded,
      accent: Color(0xFFEA580C),
    ),
    _TrackerMilestone(
      id: 'ms-stairs',
      order: 3,
      title: 'Stairwells & Exits Cleared',
      detail:
          'Confirm everyone descended via stairwells and fire doors remained closed behind them.',
      icon: Icons.stairs_rounded,
      accent: AppTheme.warningAmber,
    ),
    _TrackerMilestone(
      id: 'ms-muster',
      order: 4,
      title: 'Assembly Roll Call Verified',
      detail:
          'Account for all employees and visitors at designated muster zones and flag anyone needing aid.',
      icon: Icons.groups_rounded,
      accent: Color(0xFF0284C7),
    ),
    _TrackerMilestone(
      id: 'ms-allclear',
      order: 5,
      title: 'Official All-Clear Issued',
      detail:
          'Hold occupants outside until emergency responders or building safety leads clear re-entry.',
      icon: Icons.verified_rounded,
      accent: AppTheme.safeGreen,
    ),
  ];

  Future<void> _confirmResetMilestones(BuildContext context) async {
    final controller = AppScope.of(context);
    if (controller.completedEvacMilestonesCount == 0) {
      return;
    }

    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset phase milestones?'),
        content: const Text(
          'This unchecks the 5 evacuation phase milestones so you can track a new drill or evacuation.',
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
      ),
    );
    if (shouldReset != true || !context.mounted) {
      return;
    }
    await controller.resetEvacMilestones();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Evacuation milestones reset.')),
    );
  }

  List<_FloorClearance> _buildFloorClearance(
    List<EmployeeStatusEntry> entries,
  ) {
    final map = <String, List<EmployeeStatusEntry>>{};
    for (final entry in entries) {
      final floor =
          entry.floor.trim().isEmpty ? 'Unassigned' : entry.floor.trim();
      map.putIfAbsent(floor, () => <EmployeeStatusEntry>[]).add(entry);
    }
    final floors = map.keys.toList()..sort();
    return floors.map((floor) {
      final group = map[floor]!;
      final safe =
          group.where((e) => e.status == EvacuationStatus.safe).length;
      final needsHelp =
          group.where((e) => e.status == EvacuationStatus.needsHelp).length;
      return _FloorClearance(
        floor: floor,
        safeCount: safe,
        totalCount: group.length,
        needsHelpCount: needsHelp,
      );
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final overall = controller.overallEvacuationProgress;
    final overallPercent = (overall * 100).round();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final stepsDone = controller.evacCompletedCount;
    const stepsTotal = AppController.totalEvacuationSteps;
    final safeDone = controller.safeEmployeesCount;
    final staffTotal = controller.employeeStatuses.length;
    final milestonesDone = controller.completedEvacMilestonesCount;
    const milestonesTotal = AppController.totalEvacMilestones;
    final checklistDone = controller.checklistCompletedCount;
    final checklistTotal = controller.checklistItems.length;
    final guidesDone = controller.reviewedGuidesCount;
    final guidesTotal = controller.responseGuides.length;
    final trainingDone = controller.completedTrainingCount;
    const trainingTotal = AppController.totalTrainingModules;

    final floorClearance = _buildFloorClearance(controller.employeeStatuses);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evacuation Progress Tracker'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Reset milestones',
            onPressed: milestonesDone == 0
                ? null
                : () => _confirmResetMilestones(context),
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
                _ProgressHeroCard(
                  progress: overall,
                  percent: overallPercent,
                  milestonesDone: milestonesDone,
                  milestonesTotal: milestonesTotal,
                  safeDone: safeDone,
                  staffTotal: staffTotal,
                  onOpenChecklist: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EvacuationChecklistScreen(),
                      ),
                    );
                  },
                  onOpenRollCall: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EvacuationStatusScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                SectionHeader(
                  title: 'Evacuation Phase Milestones',
                  trailing: Text(
                    '$milestonesDone/$milestonesTotal verified',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(height: 10),
                ...List<Widget>.generate(_milestones.length, (index) {
                  final milestone = _milestones[index];
                  final isDone = controller.isEvacMilestoneDone(milestone.id);
                  final isLast = index == _milestones.length - 1;
                  return _MilestoneRow(
                    milestone: milestone,
                    isDone: isDone,
                    isLast: isLast,
                    onToggle: () => controller.toggleEvacMilestone(milestone.id),
                  );
                }),
                const SizedBox(height: 20),
                SectionHeader(
                  title: 'Floor-by-Floor Clearance',
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EvacuationStatusScreen(),
                        ),
                      );
                    },
                    child: const Text('Roll Call'),
                  ),
                ),
                const SizedBox(height: 8),
                if (floorClearance.isEmpty)
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    color: scheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color:
                            scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
                      ),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Add employees in Roll Call to track floor-by-floor clearance.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...floorClearance.map(
                    (floor) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FloorClearanceCard(
                        clearance: floor,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const EvacuationStatusScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                const SectionHeader(title: 'Tracker Breakdown'),
                const SizedBox(height: 10),
                _BreakdownCard(
                  icon: Icons.directions_run_rounded,
                  title: 'Live Evacuation Checklist',
                  subtitle: '$stepsDone/$stepsTotal steps verified (25% weight)',
                  value: stepsTotal == 0 ? 0 : stepsDone / stepsTotal,
                  accent: AppTheme.alertCrimson,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EvacuationChecklistScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                _BreakdownCard(
                  icon: Icons.groups_rounded,
                  title: 'Employee Roll Call',
                  subtitle: '$safeDone/$staffTotal marked Safe (25% weight)',
                  value: staffTotal == 0 ? 0 : safeDone / staffTotal,
                  accent: AppTheme.safeGreen,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EvacuationStatusScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                _BreakdownCard(
                  icon: Icons.checklist_rounded,
                  title: 'Building Safety Checklist',
                  subtitle:
                      '$checklistDone/$checklistTotal checks completed (15% weight)',
                  value:
                      checklistTotal == 0 ? 0 : checklistDone / checklistTotal,
                  accent: AppTheme.seedPrimary,
                ),
                const SizedBox(height: 8),
                _BreakdownCard(
                  icon: Icons.menu_book_rounded,
                  title: 'Response Guides Reviewed',
                  subtitle: '$guidesDone/$guidesTotal guides reviewed (15% weight)',
                  value: guidesTotal == 0 ? 0 : guidesDone / guidesTotal,
                  accent: AppTheme.warningAmber,
                ),
                const SizedBox(height: 8),
                _BreakdownCard(
                  icon: Icons.school_rounded,
                  title: 'Safety Training Modules',
                  subtitle: '$trainingDone/$trainingTotal modules completed',
                  value: trainingTotal == 0 ? 0 : trainingDone / trainingTotal,
                  accent: const Color(0xFF6366F1),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SafetyTrainingScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withAlpha(140),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.info_outline_rounded,
                        size: 17,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'All progress metrics are calculated offline from local drill and preparation records on this device.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                        ),
                      ),
                    ],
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

class _ProgressHeroCard extends StatelessWidget {
  const _ProgressHeroCard({
    required this.progress,
    required this.percent,
    required this.milestonesDone,
    required this.milestonesTotal,
    required this.safeDone,
    required this.staffTotal,
    required this.onOpenChecklist,
    required this.onOpenRollCall,
  });

  final double progress;
  final int percent;
  final int milestonesDone;
  final int milestonesTotal;
  final int safeDone;
  final int staffTotal;
  final VoidCallback onOpenChecklist;
  final VoidCallback onOpenRollCall;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final statusLabel = percent >= 85
        ? 'Evacuation Ready'
        : (percent >= 45 ? 'In Progress' : 'Action Needed');
    final arcColor = percent >= 85
        ? const Color(0xFF4ADE80)
        : (percent >= 45 ? const Color(0xFFFBBF24) : const Color(0xFF5EEAD4));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const <Color>[
                  Color(0xFF0D2F32),
                  Color(0xFF134E4A),
                  Color(0xFF0F172A),
                ]
              : const <Color>[
                  AppTheme.seedPrimary,
                  Color(0xFF115E59),
                  Color(0xFF134E4A),
                ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: isDark
            ? Border.all(color: const Color(0xFF2DD4BF).withAlpha(55))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 96,
                height: 96,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CustomPaint(
                      painter: _TrackerGaugePainter(
                        progress: value,
                        trackColor: Colors.white.withAlpha(44),
                        progressColor: arcColor,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              '$percent%',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    height: 1.0,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'OVERALL',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: Colors.white.withAlpha(190),
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(28),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        statusLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: arcColor,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Evacuation Progress',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$milestonesDone/$milestonesTotal phases · $safeDone/$staffTotal Safe',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withAlpha(224),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.tonalIcon(
                onPressed: onOpenChecklist,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.seedPrimary,
                  minimumSize: const Size(0, 36),
                ),
                icon: const Icon(Icons.fact_check_outlined, size: 16),
                label: const Text('Live Checklist'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenRollCall,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withAlpha(170)),
                  minimumSize: const Size(0, 36),
                ),
                icon: const Icon(Icons.groups_outlined, size: 16),
                label: const Text('Roll Call'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrackerGaugePainter extends CustomPainter {
  const _TrackerGaugePainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = progressColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrackerGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({
    required this.milestone,
    required this.isDone,
    required this.isLast,
    required this.onToggle,
  });

  final _TrackerMilestone milestone;
  final bool isDone;
  final bool isLast;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = isDone ? AppTheme.safeGreen : milestone.accent;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 38,
            child: Column(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent.withAlpha(isDark ? 56 : 26),
                    shape: BoxShape.circle,
                    border: Border.all(color: accent, width: 1.8),
                  ),
                  child: Center(
                    child: isDone
                        ? Icon(Icons.check_rounded, size: 18, color: accent)
                        : Text(
                            '${milestone.order}',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: isDone
                          ? AppTheme.safeGreen
                          : scheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                color: scheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDone
                        ? AppTheme.safeGreen.withAlpha(isDark ? 105 : 65)
                        : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
                  ),
                ),
                child: InkWell(
                  key: Key('tracker_milestone_${milestone.id}'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: onToggle,
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Checkbox(
                          value: isDone,
                          onChanged: (_) => onToggle(),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  milestone.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        decoration: isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  milestone.detail,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        height: 1.35,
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
            ),
          ),
        ],
      ),
    );
  }
}

class _FloorClearanceCard extends StatelessWidget {
  const _FloorClearanceCard({
    required this.clearance,
    required this.onTap,
  });

  final _FloorClearance clearance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final ratio = clearance.totalCount == 0
        ? 0.0
        : clearance.safeCount / clearance.totalCount;
    final allClear = clearance.safeCount == clearance.totalCount;
    final accent = clearance.needsHelpCount > 0
        ? AppTheme.alertCrimson
        : (allClear ? AppTheme.safeGreen : AppTheme.warningAmber);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: clearance.needsHelpCount > 0
              ? AppTheme.alertCrimson.withAlpha(isDark ? 115 : 80)
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      clearance.floor,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  if (clearance.needsHelpCount > 0) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.alertCrimson.withAlpha(isDark ? 52 : 24),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${clearance.needsHelpCount} Needs Help',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: isDark
                                  ? const Color(0xFFFCA5A5)
                                  : AppTheme.alertCrimson,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    '${clearance.safeCount}/${clearance.totalCount} Safe',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio.clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: scheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.accent,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double value;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final clamped = value.clamp(0.0, 1.0);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withAlpha(isDark ? 48 : 22),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          '${(clamped * 100).round()}%',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: clamped,
                        minHeight: 5,
                        backgroundColor: scheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackerMilestone {
  const _TrackerMilestone({
    required this.id,
    required this.order,
    required this.title,
    required this.detail,
    required this.icon,
    required this.accent,
  });

  final String id;
  final int order;
  final String title;
  final String detail;
  final IconData icon;
  final Color accent;
}

class _FloorClearance {
  const _FloorClearance({
    required this.floor,
    required this.safeCount,
    required this.totalCount,
    required this.needsHelpCount,
  });

  final String floor;
  final int safeCount;
  final int totalCount;
  final int needsHelpCount;
}

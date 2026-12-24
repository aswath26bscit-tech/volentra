import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'evacuation_progress_tracker_screen.dart';
import 'exit_routes_screen.dart';
import 'settings_screen.dart';

class EvacuationChecklistScreen extends StatefulWidget {
  const EvacuationChecklistScreen({super.key});

  @override
  State<EvacuationChecklistScreen> createState() =>
      _EvacuationChecklistScreenState();
}

class _EvacuationChecklistScreenState extends State<EvacuationChecklistScreen> {
  static const List<_EvacStage> _stages = <_EvacStage>[
    _EvacStage(
      id: 'stage-immediate',
      title: '1. Immediate Action',
      subtitle: 'First 15 seconds after alarm sounds',
      accent: AppTheme.alertCrimson,
      icon: Icons.notifications_active_rounded,
      items: <_EvacStepItem>[
        _EvacStepItem(
          id: 'evac-stop-work',
          title: 'Stop work & leave belongings',
          detail: 'Do not pack laptops, backpacks, jackets, or desk items.',
          isCritical: true,
        ),
        _EvacStepItem(
          id: 'evac-alert-nearby',
          title: 'Alert nearby colleagues & visitors',
          detail: 'Call out clearly and check nearby meeting rooms or booths.',
          isCritical: true,
        ),
        _EvacStepItem(
          id: 'evac-essentials',
          title: 'Grab only immediate essentials',
          detail:
              'Take ID badge, phone, or prescription glasses only if already in hand.',
          isCritical: false,
        ),
        _EvacStepItem(
          id: 'evac-door-heat',
          title: 'Check door temperature before opening',
          detail:
              'Use the back of your hand. If warm or smoky, switch to your alternate exit.',
          isCritical: true,
        ),
      ],
    ),
    _EvacStage(
      id: 'stage-exit',
      title: '2. Exit the Building Safely',
      subtitle: 'Moving through corridors and stairwells',
      accent: AppTheme.warningAmber,
      icon: Icons.stairs_rounded,
      items: <_EvacStepItem>[
        _EvacStepItem(
          id: 'evac-close-doors',
          title: 'Close doors behind you (do not lock)',
          detail: 'Closed fire doors slow heat and toxic smoke spread.',
          isCritical: true,
        ),
        _EvacStepItem(
          id: 'evac-no-elevators',
          title: 'Use stairwells only — never elevators',
          detail:
              'Walk briskly in single file holding the handrail on the right.',
          isCritical: true,
        ),
        _EvacStepItem(
          id: 'evac-stay-low',
          title: 'Stay low beneath any smoke',
          detail:
              'Drop to hands and knees if corridors become hazy or smell smoky.',
          isCritical: true,
        ),
        _EvacStepItem(
          id: 'evac-assist-mobility',
          title: 'Confirm mobility & buddy support',
          detail:
              'Escort anyone needing step-free help to the Area of Refuge and alert the warden.',
          isCritical: false,
        ),
      ],
    ),
    _EvacStage(
      id: 'stage-assembly',
      title: '3. Assembly & All-Clear',
      subtitle: 'Once outside the building',
      accent: AppTheme.safeGreen,
      icon: Icons.groups_rounded,
      items: <_EvacStepItem>[
        _EvacStepItem(
          id: 'evac-clear-lanes',
          title: 'Move away from entrances & fire lanes',
          detail: 'Keep driveways and lobby doors unobstructed for responders.',
          isCritical: false,
        ),
        _EvacStepItem(
          id: 'evac-muster',
          title: 'Proceed to your assembly point',
          detail: 'Head directly to the designated safe outdoor gathering zone.',
          isCritical: true,
        ),
        _EvacStepItem(
          id: 'evac-warden-checkin',
          title: 'Check in with your floor warden',
          detail:
              'Report anyone missing, injured, or waiting in an Area of Refuge.',
          isCritical: true,
        ),
        _EvacStepItem(
          id: 'evac-wait-allclear',
          title: 'Wait for official All-Clear',
          detail:
              'Never re-enter the building until emergency responders authorize it.',
          isCritical: true,
        ),
      ],
    ),
  ];

  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _timerRunning = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
      return;
    }
    setState(() => _timerRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() => _elapsedSeconds++);
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _timerRunning = false;
      _elapsedSeconds = 0;
    });
  }

  String _formatElapsed(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _copyNumber(String number) async {
    await Clipboard.setData(ClipboardData(text: number));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied emergency number: $number')),
    );
  }

  Future<void> _confirmReset() async {
    final controller = AppScope.of(context);
    if (controller.evacCompletedCount == 0 && _elapsedSeconds == 0) {
      return;
    }

    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset evacuation checklist?'),
        content: const Text(
          'This clears all checked evacuation steps and resets the drill timer.',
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

    if (shouldReset != true || !mounted) {
      return;
    }
    _resetTimer();
    await controller.resetEvacChecklist();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Evacuation checklist reset.')),
    );
  }

  Future<void> _toggleStep(String stepId) async {
    final controller = AppScope.of(context);
    final before = controller.evacCompletedCount;
    final total = _stages.fold<int>(0, (sum, s) => sum + s.items.length);
    await controller.toggleEvacStep(stepId);
    if (!mounted) {
      return;
    }
    if (before < total && controller.evacCompletedCount == total) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Evacuation checklist complete! Stay at the assembly point until All-Clear.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final profile = controller.profile;
    final totalSteps = _stages.fold<int>(0, (sum, s) => sum + s.items.length);
    final completed = controller.evacCompletedCount;
    final progress = totalSteps == 0 ? 0.0 : completed / totalSteps;
    final isComplete = completed >= totalSteps;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final primaryExit = profile.primaryExit.trim();
    final assemblyPoint = profile.assemblyPoint.trim();
    final emergencyNumber = profile.emergencyNumber.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evacuation Checklist'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EvacuationProgressTrackerScreen(),
                ),
              );
            },
            icon: const Icon(Icons.track_changes_rounded, size: 17),
            label: const Text('Tracker'),
          ),
          IconButton(
            tooltip: 'Reset checklist',
            onPressed: (completed == 0 && _elapsedSeconds == 0)
                ? null
                : _confirmReset,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isComplete
                          ? (isDark
                              ? const <Color>[
                                  Color(0xFF052E16),
                                  Color(0xFF14532D),
                                ]
                              : const <Color>[
                                  Color(0xFF15803D),
                                  Color(0xFF16A34A),
                                ])
                          : (isDark
                              ? const <Color>[
                                  Color(0xFF450A0A),
                                  Color(0xFF7F1D1D),
                                ]
                              : const <Color>[
                                  Color(0xFFB91C1C),
                                  Color(0xFFDC2626),
                                ]),
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(32),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              isComplete
                                  ? Icons.verified_rounded
                                  : Icons.directions_run_rounded,
                              color: Colors.white,
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  isComplete
                                      ? 'All Evacuation Steps Complete'
                                      : 'Live Evacuation Checklist',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$completed/$totalSteps steps verified · Use stairs only',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.white.withAlpha(224),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(30),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _formatElapsed(_elapsedSeconds),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 7,
                          backgroundColor: Colors.white.withAlpha(46),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          FilledButton.tonalIcon(
                            key: const Key('evac_timer_toggle_button'),
                            onPressed: _toggleTimer,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: isComplete
                                  ? const Color(0xFF166534)
                                  : const Color(0xFF991B1B),
                              minimumSize: const Size(0, 36),
                            ),
                            icon: Icon(
                              _timerRunning
                                  ? Icons.pause_rounded
                                  : Icons.timer_outlined,
                              size: 16,
                            ),
                            label: Text(
                              _timerRunning
                                  ? 'Pause Timer'
                                  : (_elapsedSeconds == 0
                                      ? 'Start Drill Timer'
                                      : 'Resume Timer'),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const ExitRoutesScreen(
                                    initialRoute: ExitRouteOption.primary,
                                  ),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withAlpha(170),
                              ),
                              minimumSize: const Size(0, 36),
                            ),
                            icon: const Icon(Icons.map_outlined, size: 16),
                            label: const Text('Exit Map'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        _RefBadge(
                          icon: Icons.exit_to_app_rounded,
                          label: primaryExit.isEmpty
                              ? 'Exit: Not set'
                              : 'Exit: $primaryExit',
                        ),
                        _RefBadge(
                          icon: Icons.groups_rounded,
                          label: assemblyPoint.isEmpty
                              ? 'Assembly: Not set'
                              : 'Assembly: $assemblyPoint',
                        ),
                        if (emergencyNumber.isNotEmpty)
                          ActionChip(
                            avatar: const Icon(Icons.copy_rounded, size: 15),
                            label: Text('Call $emergencyNumber'),
                            onPressed: () => _copyNumber(emergencyNumber),
                          )
                        else
                          ActionChip(
                            avatar: const Icon(Icons.edit_outlined, size: 15),
                            label: const Text('Set Exit Plan'),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SettingsScreen(),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ..._stages.map((stage) {
                  final stageDone = stage.items
                      .where((item) => controller.isEvacStepCompleted(item.id))
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _EvacStageCard(
                      stage: stage,
                      completedCount: stageDone,
                      isItemCompleted: controller.isEvacStepCompleted,
                      onToggleItem: _toggleStep,
                    ),
                  );
                }),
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
                          'Never delay exiting in a real emergency to tap a checklist. Prioritize immediate life safety and follow floor warden instructions.',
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

class _RefBadge extends StatelessWidget {
  const _RefBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: scheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _EvacStageCard extends StatelessWidget {
  const _EvacStageCard({
    required this.stage,
    required this.completedCount,
    required this.isItemCompleted,
    required this.onToggleItem,
  });

  final _EvacStage stage;
  final int completedCount;
  final bool Function(String id) isItemCompleted;
  final ValueChanged<String> onToggleItem;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final allDone = completedCount == stage.items.length;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: allDone
              ? AppTheme.safeGreen.withAlpha(isDark ? 95 : 60)
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                width: 4,
                color: allDone ? AppTheme.safeGreen : stage.accent,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: (allDone
                                      ? AppTheme.safeGreen
                                      : stage.accent)
                                  .withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              allDone ? Icons.check_circle_rounded : stage.icon,
                              size: 20,
                              color: allDone
                                  ? AppTheme.safeGreen
                                  : stage.accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  stage.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  stage.subtitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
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
                              '$completedCount/${stage.items.length}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...stage.items.map((item) {
                        final checked = isItemCompleted(item.id);
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => onToggleItem(item.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Checkbox(
                                  key: Key('evac_step_${item.id}'),
                                  value: checked,
                                  onChanged: (_) => onToggleItem(item.id),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      decoration: checked
                                                          ? TextDecoration
                                                              .lineThrough
                                                          : null,
                                                      color: checked
                                                          ? scheme
                                                              .onSurfaceVariant
                                                          : scheme.onSurface,
                                                    ),
                                              ),
                                            ),
                                            if (item.isCritical) ...<Widget>[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.alertCrimson
                                                      .withAlpha(
                                                    isDark ? 48 : 22,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                ),
                                                child: Text(
                                                  'KEY',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: isDark
                                                            ? const Color(
                                                                0xFFFCA5A5,
                                                              )
                                                            : AppTheme
                                                                .alertCrimson,
                                                        fontSize: 9,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.detail,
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
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EvacStage {
  const _EvacStage({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.icon,
    required this.items,
  });

  final String id;
  final String title;
  final String subtitle;
  final Color accent;
  final IconData icon;
  final List<_EvacStepItem> items;
}

class _EvacStepItem {
  const _EvacStepItem({
    required this.id,
    required this.title,
    required this.detail,
    required this.isCritical,
  });

  final String id;
  final String title;
  final String detail;
  final bool isCritical;
}

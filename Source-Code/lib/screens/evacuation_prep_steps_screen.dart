import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'emergency_contacts_screen.dart';
import 'exit_routes_screen.dart';
import 'fire_safety_screen.dart';
import 'guide_detail_screen.dart';
import 'settings_screen.dart';

class EvacuationPrepStepsScreen extends StatefulWidget {
  const EvacuationPrepStepsScreen({super.key});

  @override
  State<EvacuationPrepStepsScreen> createState() =>
      _EvacuationPrepStepsScreenState();
}

class _EvacuationPrepStepsScreenState extends State<EvacuationPrepStepsScreen> {
  final Set<int> _reviewedPhases = <int>{};

  static const List<_PrepPhaseData> _phases = <_PrepPhaseData>[
    _PrepPhaseData(
      number: 1,
      title: 'Map Your Two Exit Routes',
      duration: '~3 min',
      accent: AppTheme.seedPrimary,
      icon: Icons.alt_route_rounded,
      summary:
          'Walk both your nearest stairwell and a backup route in the opposite direction before an emergency happens.',
      actions: <String>[
        'Locate your primary exit stairwell and count turns from your desk.',
        'Identify an alternate stairwell in case smoke blocks the main hallway.',
        'Find the closest fire-rated Area of Refuge for step-free needs.',
        'Confirm your outdoor assembly point well clear of fire lanes.',
      ],
      actionLabel: 'Open Exit Map',
      actionType: _PhaseAction.exitMap,
    ),
    _PrepPhaseData(
      number: 2,
      title: 'Save Office Details & Contacts',
      duration: '~2 min',
      accent: Color(0xFF0284C7),
      icon: Icons.contact_phone_outlined,
      summary:
          'Keep critical building details and phone numbers saved offline so you never search for them during an alarm.',
      actions: <String>[
        'Save your floor, zone/wing, exits, and assembly point in Office Profile.',
        'Record your local emergency dispatch and 24/7 security desk numbers.',
        'Save your floor warden name, desk location, and extension.',
        'Confirm an out-of-area personal check-in contact.',
      ],
      actionLabel: 'Edit Profile',
      actionType: _PhaseAction.profile,
    ),
    _PrepPhaseData(
      number: 3,
      title: 'Inspect Safety Equipment Locations',
      duration: '~3 min',
      accent: AppTheme.warningAmber,
      icon: Icons.fire_extinguisher_outlined,
      summary:
          'Spot where emergency tools and alarm triggers sit along your daily route so you can respond immediately.',
      actions: <String>[
        'Locate the nearest manual fire alarm pull station.',
        'Check the closest fire extinguisher and confirm the gauge is green.',
        'Note the location of the floor first-aid kit and AED cabinet.',
        'Verify emergency exit signs are illuminated and unobstructed.',
      ],
      actionLabel: 'Fire Safety',
      actionType: _PhaseAction.fireSafety,
    ),
    _PrepPhaseData(
      number: 4,
      title: 'Prepare Your Workspace & Buddy Plan',
      duration: '~2 min',
      accent: Color(0xFF7C3AED),
      icon: Icons.accessibility_new_rounded,
      summary:
          'Keep personal essentials within quick reach and confirm everyone on your team can evacuate safely.',
      actions: <String>[
        'Keep desk walkways free of bags, boxes, and loose cables.',
        'Keep ID badge, glasses, and small flashlight easy to grab if safe.',
        'Never plan to delay evacuation for laptops, coats, or backpacks.',
        'Assign a buddy for colleagues who need mobility, vision, or hearing support.',
      ],
      actionLabel: 'Contacts',
      actionType: _PhaseAction.contacts,
    ),
    _PrepPhaseData(
      number: 5,
      title: 'Review Response Guides & Practice',
      duration: '~5 min',
      accent: AppTheme.safeGreen,
      icon: Icons.verified_outlined,
      summary:
          'Turn preparation into muscle memory by reviewing hazard guides and participating in scheduled drills.',
      actions: <String>[
        'Read the Fire & Alarm, Smoke, and Earthquake evacuation guides.',
        'Take part in scheduled office drills and report blocked doors.',
        'Compare your saved app details with the posted floor placard.',
        'Check off all items in the Building Safety Checklist.',
      ],
      actionLabel: 'Fire Guide',
      actionType: _PhaseAction.fireGuide,
    ),
  ];

  void _handlePhaseAction(_PhaseAction action) {
    Widget destination;
    switch (action) {
      case _PhaseAction.exitMap:
        destination = const ExitRoutesScreen();
      case _PhaseAction.profile:
        destination = const SettingsScreen();
      case _PhaseAction.fireSafety:
        destination = const FireSafetyScreen();
      case _PhaseAction.contacts:
        destination = const EmergencyContactsScreen();
      case _PhaseAction.fireGuide:
        destination = const GuideDetailScreen(guideId: 'guide-fire');
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  void _togglePhase(int number) {
    setState(() {
      if (_reviewedPhases.contains(number)) {
        _reviewedPhases.remove(number);
      } else {
        _reviewedPhases.add(number);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final checklistDone = controller.checklistCompletedCount;
    final checklistTotal = controller.checklistItems.length;
    final reviewedCount = _reviewedPhases.length;
    final progress = _phases.isEmpty ? 0.0 : reviewedCount / _phases.length;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evacuation Preparation Steps'),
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
                    borderRadius: BorderRadius.circular(22),
                    border: isDark
                        ? Border.all(
                            color: const Color(0xFF2DD4BF).withAlpha(55),
                          )
                        : null,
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
                              color: Colors.white.withAlpha(28),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.stairs_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '5-Phase Preparation Roadmap',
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
                                  'Complete these ~15 minutes of steps before an alarm sounds.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.white.withAlpha(222),
                                      ),
                                ),
                              ],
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
                          _BannerPill(
                            label: '$reviewedCount/${_phases.length} phases reviewed',
                          ),
                          _BannerPill(
                            label: 'Checklist $checklistDone/$checklistTotal done',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ...List<Widget>.generate(_phases.length, (index) {
                  final phase = _phases[index];
                  final isLast = index == _phases.length - 1;
                  final isDone = _reviewedPhases.contains(phase.number);

                  return _PhaseTimelineCard(
                    phase: phase,
                    isLast: isLast,
                    isDone: isDone,
                    onToggleDone: () => _togglePhase(phase.number),
                    onAction: () => _handlePhaseAction(phase.actionType),
                  );
                }),
                const SizedBox(height: 8),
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
                          'Use the Prepare tab Building Safety Checklist to persist your individual item check-offs offline.',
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

class _BannerPill extends StatelessWidget {
  const _BannerPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(26),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _PhaseTimelineCard extends StatelessWidget {
  const _PhaseTimelineCard({
    required this.phase,
    required this.isLast,
    required this.isDone,
    required this.onToggleDone,
    required this.onAction,
  });

  final _PrepPhaseData phase;
  final bool isLast;
  final bool isDone;
  final VoidCallback onToggleDone;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final nodeAccent = isDone ? AppTheme.safeGreen : phase.accent;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 40,
            child: Column(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: nodeAccent.withAlpha(isDark ? 56 : 26),
                    shape: BoxShape.circle,
                    border: Border.all(color: nodeAccent, width: 1.8),
                  ),
                  child: Center(
                    child: isDone
                        ? Icon(Icons.check_rounded, size: 18, color: nodeAccent)
                        : Text(
                            '0${phase.number}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: nodeAccent,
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
                      color: scheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                color: scheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: isDone
                        ? AppTheme.safeGreen.withAlpha(isDark ? 95 : 60)
                        : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: phase.accent.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              phase.icon,
                              size: 19,
                              color: phase.accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  phase.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  'Phase ${phase.number} · ${phase.duration}',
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
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        phase.summary,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                      ),
                      const SizedBox(height: 10),
                      ...phase.actions.map(
                        (action) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(top: 6),
                                decoration: BoxDecoration(
                                  color: phase.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  action,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(height: 1.38),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          FilledButton.tonalIcon(
                            key: Key('prep_phase_toggle_${phase.number}'),
                            onPressed: onToggleDone,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            icon: Icon(
                              isDone
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 16,
                            ),
                            label: Text(isDone ? 'Reviewed' : 'Mark Reviewed'),
                          ),
                          OutlinedButton.icon(
                            onPressed: onAction,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            icon: const Icon(Icons.open_in_new_rounded, size: 15),
                            label: Text(phase.actionLabel),
                          ),
                        ],
                      ),
                    ],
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

enum _PhaseAction {
  exitMap,
  profile,
  fireSafety,
  contacts,
  fireGuide,
}

class _PrepPhaseData {
  const _PrepPhaseData({
    required this.number,
    required this.title,
    required this.duration,
    required this.accent,
    required this.icon,
    required this.summary,
    required this.actions,
    required this.actionLabel,
    required this.actionType,
  });

  final int number;
  final String title;
  final String duration;
  final Color accent;
  final IconData icon;
  final String summary;
  final List<String> actions;
  final String actionLabel;
  final _PhaseAction actionType;
}

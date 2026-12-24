import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'evacuation_checklist_screen.dart';
import 'exit_routes_screen.dart';

enum _ProcedureType {
  fire('Fire / Alarm', Icons.local_fire_department_rounded, AppTheme.alertCrimson),
  smoke('Heavy Smoke', Icons.cloud_outlined, AppTheme.warningAmber),
  earthquake('Earthquake', Icons.landscape_rounded, Color(0xFF0284C7)),
  powerOutage('Power Outage', Icons.bolt_rounded, Color(0xFF7C3AED));

  const _ProcedureType(this.label, this.icon, this.accent);
  final String label;
  final IconData icon;
  final Color accent;
}

enum _ViewMode {
  guided,
  allSteps,
}

class EvacuationProceduresScreen extends StatefulWidget {
  const EvacuationProceduresScreen({super.key});

  @override
  State<EvacuationProceduresScreen> createState() =>
      _EvacuationProceduresScreenState();
}

class _EvacuationProceduresScreenState
    extends State<EvacuationProceduresScreen> {
  _ProcedureType _selectedType = _ProcedureType.fire;
  _ViewMode _viewMode = _ViewMode.guided;
  int _currentStepIndex = 0;

  static const Map<_ProcedureType, List<_ProcedureStep>> _procedures =
      <_ProcedureType, List<_ProcedureStep>>{
    _ProcedureType.fire: <_ProcedureStep>[
      _ProcedureStep(
        timeWindow: '0:00 – 0:15',
        title: 'Stop Work & Alert Nearby People',
        instruction:
            'Immediately stop what you are doing. Leave laptops, coats, and backpacks at your desk. Alert colleagues and visitors nearby; pull the manual fire alarm if it is not yet ringing.',
        whyItMatters:
            'Fast departure saves critical seconds before heat and smoke block hallways.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: '0:15 – 0:30',
        title: 'Check Closed Doors for Heat',
        instruction:
            'Lightly place the back of your hand against the closed door and metal handle. If warm or smoke seeps through cracks, keep it shut and pivot to your alternate stairwell.',
        whyItMatters:
            'Opening a door to an active fire can trigger a sudden burst of flames and smoke.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: '0:30 – 0:45',
        title: 'Close Doors Behind You (Unlocked)',
        instruction:
            'As the last person leaves a room, close the door firmly without locking it. Keep fire-rated stairwell doors shut after passing through.',
        whyItMatters:
            'Closed doors confine heat and slow toxic smoke spread across the floor.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: '0:45 – 2:00',
        title: 'Descend via Stairwells Only',
        instruction:
            'Move calmly in single file holding the right-side handrail. Never use elevators. If assisting someone who cannot use stairs, escort them to the Area of Refuge and notify responders.',
        whyItMatters:
            'Elevators can lose power or open directly onto a smoke-filled fire floor.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: '2:00 – 3:00',
        title: 'Move Clear to Your Assembly Point',
        instruction:
            'Exit the building and walk straight to your designated outdoor muster zone well clear of building entrances, glass facades, and fire lanes.',
        whyItMatters:
            'Clear driveways allow fire engines and ambulances immediate access.',
        isCritical: false,
      ),
      _ProcedureStep(
        timeWindow: 'After Exit',
        title: 'Check In & Wait for All-Clear',
        instruction:
            'Report directly to your floor warden for headcount. Share the last known location of anyone missing or injured. Never re-enter until emergency responders declare All-Clear.',
        whyItMatters:
            'Accurate roll call helps rescue teams prioritize search efforts safely.',
        isCritical: true,
      ),
    ],
    _ProcedureType.smoke: <_ProcedureStep>[
      _ProcedureStep(
        timeWindow: '0:00 – 0:15',
        title: 'Drop Low Below the Smoke Layer',
        instruction:
            'Crouch or crawl on hands and knees where air is cooler and visibility is clearest. Cover your nose and mouth with a dry or damp cloth if available.',
        whyItMatters:
            'Toxic gases and heat rise toward the ceiling within seconds.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: '0:15 – 0:45',
        title: 'Orient Along the Wall Toward an Alternate Exit',
        instruction:
            'Keep one hand on the corridor wall so you stay oriented. If your primary stairwell fills with smoke, turn back immediately, close the door, and head to your alternate stairwell.',
        whyItMatters:
            'Smoke causes rapid disorientation even in familiar office corridors.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: 'If Trapped',
        title: 'Shelter, Seal Gaps & Signal Responders',
        instruction:
            'Enter a room with an exterior window, close the door, and block bottom gaps with coats or towels. Call emergency services with your exact floor and room number, then wave a flashlight or cloth.',
        whyItMatters:
            'A sealed room dramatically extends safe breathing time while rescue arrives.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: 'After Exit',
        title: 'Seek Fresh Air & Medical Evaluation',
        instruction:
            'Move upwind at the assembly point. Alert paramedics if you inhaled smoke, feel dizzy, or have trouble breathing.',
        whyItMatters:
            'Smoke inhalation symptoms can worsen gradually after leaving the building.',
        isCritical: false,
      ),
    ],
    _ProcedureType.earthquake: <_ProcedureStep>[
      _ProcedureStep(
        timeWindow: 'During Shaking',
        title: 'Drop, Cover, and Hold On',
        instruction:
            'Drop to your hands and knees, take cover under a sturdy desk away from windows and tall shelves, and shield your head and neck with one arm.',
        whyItMatters:
            'Falling ceilings, lights, and glass cause most earthquake injuries.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: 'Wait',
        title: 'Stay Put Until Shaking Stops Completely',
        instruction:
            'Remain sheltered indoors until movement stops. Do not run toward exits or stand in doorways while the building is shaking.',
        whyItMatters:
            'Running during shaking sharply increases fall and impact injuries.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: 'Post-Quake',
        title: 'Check Hazards & Evacuate via Stairs',
        instruction:
            'Watch for broken glass, exposed wires, or gas odors. Never use elevators or light flames. Descend carefully via stairwells to open outdoor space.',
        whyItMatters:
            'Aftershocks and damaged shafts make elevators unsafe immediately after quakes.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: 'Outside',
        title: 'Avoid Facades & Prepare for Aftershocks',
        instruction:
            'Assemble in open space away from buildings, trees, and utility poles. Use text messages rather than voice calls to conserve network capacity.',
        whyItMatters:
            'Damaged exterior glass or cladding can fall during aftershocks.',
        isCritical: false,
      ),
    ],
    _ProcedureType.powerOutage: <_ProcedureStep>[
      _ProcedureStep(
        timeWindow: '0:00 – 0:15',
        title: 'Pause for Emergency Lighting',
        instruction:
            'Stay seated for a few seconds until backup corridor lighting illuminates. Avoid rushing through sudden darkness around desks and cables.',
        whyItMatters:
            'Preventing panic trips keeps evacuation aisles unobstructed.',
        isCritical: false,
      ),
      _ProcedureStep(
        timeWindow: '0:15 – 1:00',
        title: 'Await Official Instruction or Alarm',
        instruction:
            'Use your phone screen or small flashlight conservatively to save battery. Only evacuate immediately if an alarm sounds, smoke is present, or wardens direct an exit.',
        whyItMatters:
            'Preserving battery keeps emergency communication available longer.',
        isCritical: false,
      ),
      _ProcedureStep(
        timeWindow: 'Exit',
        title: 'Take Stairwells Carefully — Skip Elevators',
        instruction:
            'Watch every landing step, hold the handrail firmly, and check on colleagues inside windowless meeting rooms or restrooms along your route.',
        whyItMatters:
            'Unstable power can trap passengers inside elevators abruptly.',
        isCritical: true,
      ),
      _ProcedureStep(
        timeWindow: 'Exit Doors',
        title: 'Verify Doors Release & Muster Outside',
        instruction:
            'Fail-safe magnetic locks normally release during outages. If a door resists, notify your warden immediately and use the alternate stairwell to reach the assembly point.',
        whyItMatters:
            'Reporting stuck doors quickly protects anyone evacuating behind you.',
        isCritical: true,
      ),
    ],
  };

  void _selectType(_ProcedureType type) {
    setState(() {
      _selectedType = type;
      _currentStepIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final steps = _procedures[_selectedType]!;
    final safeIndex = _currentStepIndex.clamp(0, steps.length - 1);
    final currentStep = steps[safeIndex];
    final accent = _selectedType.accent;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evacuation Procedures'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ExitRoutesScreen(),
                ),
              );
            },
            icon: const Icon(Icons.map_outlined, size: 17),
            label: const Text('Map'),
          ),
          const SizedBox(width: 8),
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
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(28),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              _selectedType.icon,
                              color: Colors.white,
                              size: 23,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Step-by-Step Evacuation Procedures',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                Text(
                                  '${_selectedType.label} · ${steps.length} sequential actions',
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
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          FilledButton.tonalIcon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const EvacuationChecklistScreen(),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppTheme.seedPrimary,
                              minimumSize: const Size(0, 36),
                            ),
                            icon: const Icon(
                              Icons.fact_check_outlined,
                              size: 16,
                            ),
                            label: const Text('Live Checklist'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _ProcedureType.values.map((type) {
                      final selected = _selectedType == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: Key('proc_type_${type.name}'),
                          avatar: Icon(
                            type.icon,
                            size: 16,
                            color: selected ? Colors.white : type.accent,
                          ),
                          label: Text(type.label),
                          selected: selected,
                          selectedColor: type.accent,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : null,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => _selectType(type),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_ViewMode>(
                    segments: const <ButtonSegment<_ViewMode>>[
                      ButtonSegment<_ViewMode>(
                        value: _ViewMode.guided,
                        label: Text('Guided Stepper'),
                        icon: Icon(Icons.view_carousel_outlined),
                      ),
                      ButtonSegment<_ViewMode>(
                        value: _ViewMode.allSteps,
                        label: Text('All Steps'),
                        icon: Icon(Icons.format_list_numbered_rounded),
                      ),
                    ],
                    selected: <_ViewMode>{_viewMode},
                    onSelectionChanged: (selection) {
                      setState(() => _viewMode = selection.first);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                if (_viewMode == _ViewMode.guided) ...<Widget>[
                  Row(
                    children: List<Widget>.generate(steps.length, (idx) {
                      final active = idx == safeIndex;
                      final done = idx < safeIndex;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: idx == steps.length - 1 ? 0 : 5,
                          ),
                          child: InkWell(
                            onTap: () => setState(() => _currentStepIndex = idx),
                            child: Container(
                              height: 7,
                              decoration: BoxDecoration(
                                color: active
                                    ? accent
                                    : (done
                                        ? AppTheme.safeGreen
                                        : scheme.surfaceContainerHighest),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  _ProcedureStepCard(
                    stepNumber: safeIndex + 1,
                    totalSteps: steps.length,
                    step: currentStep,
                    accent: accent,
                    isExpandedView: true,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('proc_prev_button'),
                          onPressed: safeIndex == 0
                              ? null
                              : () => setState(
                                    () => _currentStepIndex = safeIndex - 1,
                                  ),
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: const Text('Previous'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('proc_next_button'),
                          onPressed: safeIndex >= steps.length - 1
                              ? null
                              : () => setState(
                                    () => _currentStepIndex = safeIndex + 1,
                                  ),
                          icon: Icon(
                            safeIndex >= steps.length - 1
                                ? Icons.check_circle_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: Text(
                            safeIndex >= steps.length - 1
                                ? 'Last Step'
                                : 'Next Step',
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else
                  ...steps.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ProcedureStepCard(
                        stepNumber: entry.key + 1,
                        totalSteps: steps.length,
                        step: entry.value,
                        accent: accent,
                        isExpandedView: false,
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProcedureStepCard extends StatelessWidget {
  const _ProcedureStepCard({
    required this.stepNumber,
    required this.totalSteps,
    required this.step,
    required this.accent,
    required this.isExpandedView,
  });

  final int stepNumber;
  final int totalSteps;
  final _ProcedureStep step;
  final Color accent;
  final bool isExpandedView;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final badgeAccent = step.isCritical ? AppTheme.alertCrimson : accent;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          width: isExpandedView ? 1.6 : 1,
          color: isExpandedView
              ? accent
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(isExpandedView ? 20 : 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: badgeAccent.withAlpha(isDark ? 52 : 24),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$stepNumber',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: badgeAccent,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        'Step $stepNumber of $totalSteps',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          step.timeWindow,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (step.isCritical)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.alertCrimson
                                .withAlpha(isDark ? 52 : 24),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'CRITICAL',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isDark
                                      ? const Color(0xFFFCA5A5)
                                      : AppTheme.alertCrimson,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              step.title,
              style: (isExpandedView
                      ? Theme.of(context).textTheme.titleLarge
                      : Theme.of(context).textTheme.titleSmall)
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              step.instruction,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.48,
                  ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: badgeAccent.withAlpha(isDark ? 30 : 14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 17,
                    color: badgeAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Why it matters: ${step.whyItMatters}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.38,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProcedureStep {
  const _ProcedureStep({
    required this.timeWindow,
    required this.title,
    required this.instruction,
    required this.whyItMatters,
    required this.isCritical,
  });

  final String timeWindow;
  final String title;
  final String instruction;
  final String whyItMatters;
  final bool isCritical;
}

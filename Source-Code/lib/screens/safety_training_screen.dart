import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'safety_quiz_screen.dart';

class SafetyTrainingScreen extends StatefulWidget {
  const SafetyTrainingScreen({super.key});

  @override
  State<SafetyTrainingScreen> createState() => _SafetyTrainingScreenState();
}

class _SafetyTrainingScreenState extends State<SafetyTrainingScreen> {
  static const List<_TrainingModule> _modules = <_TrainingModule>[
    _TrainingModule(
      id: 'mod-fire-evac',
      title: 'Fire Evacuation Fundamentals',
      duration: '4 min',
      level: 'Core',
      accent: AppTheme.alertCrimson,
      icon: Icons.local_fire_department_rounded,
      summary:
          'Recognize alarms immediately, exit via stairwells, and complete assembly check-in.',
      lessons: <String>[
        'Stop work the moment an alarm sounds and leave laptops, coats, and bags behind.',
        'Check closed doors with the back of your hand before opening.',
        'Always take enclosed fire-rated stairwells — never elevators.',
        'Check in with your floor warden at the outdoor assembly point.',
      ],
      question:
          'You hear a fire alarm and remember your laptop is on your desk. What should you do?',
      options: <String>[
        'Run back quickly to grab it before smoke reaches the room.',
        'Leave it behind and evacuate immediately via the nearest stairwell.',
        'Take the elevator so you can return faster.',
      ],
      correctIndex: 1,
      explanation:
          'Equipment can be replaced; delaying evacuation puts you and emergency responders at serious risk.',
    ),
    _TrainingModule(
      id: 'mod-extinguisher',
      title: 'Fire Extinguisher Use (P.A.S.S.)',
      duration: '5 min',
      level: 'Core',
      accent: Color(0xFFEA580C),
      icon: Icons.fire_extinguisher_outlined,
      summary:
          'Learn when it is safe to attempt extinguishing and how to apply Pull–Aim–Squeeze–Sweep.',
      lessons: <String>[
        'Only fight a small, contained fire when trained and your back faces a clear exit.',
        'Pull the pin, Aim low at the base of the flames, Squeeze evenly, and Sweep side to side.',
        'Match Class A (paper/wood), B (liquids), C (electrical), or K (kitchen oil) extinguishers.',
        'If the fire grows or smoke thickens, evacuate immediately and close the door.',
      ],
      question: 'Where should you aim the fire extinguisher nozzle?',
      options: <String>[
        'At the very top of the flames.',
        'At the base of the fire.',
        'At the ceiling above the fire.',
      ],
      correctIndex: 1,
      explanation:
          'Aiming at the base targets the fuel source where the fire is burning.',
    ),
    _TrainingModule(
      id: 'mod-smoke-nav',
      title: 'Smoke & Low-Visibility Navigation',
      duration: '3 min',
      level: 'Essential',
      accent: AppTheme.warningAmber,
      icon: Icons.cloud_outlined,
      summary:
          'Protect your airway and orient safely if smoke enters an office corridor or stairwell.',
      lessons: <String>[
        'Toxic gases and heat rise toward the ceiling — stay low on hands and knees.',
        'Keep one hand on the wall to maintain direction toward your alternate stairwell.',
        'If all exits are blocked, shelter in a room with a window, seal door gaps, and call responders.',
      ],
      question: 'Why should you stay low when moving through light smoke?',
      options: <String>[
        'Cooler, clearer air stays closer to the floor.',
        'Fire doors unlock faster at floor level.',
        'It makes elevator sensors detect you.',
      ],
      correctIndex: 0,
      explanation:
          'Heat and toxic smoke rise quickly, leaving the cleanest breathable air closest to the floor.',
    ),
    _TrainingModule(
      id: 'mod-mobility-support',
      title: 'Inclusive & Mobility Evacuation',
      duration: '4 min',
      level: 'Team',
      accent: Color(0xFF0284C7),
      icon: Icons.accessible_forward_rounded,
      summary:
          'Support visitors, contractors, and colleagues needing mobility, vision, or hearing assistance.',
      lessons: <String>[
        'Always ask how the person prefers to be assisted before touching mobility aids.',
        'Use visual cues or a gentle tap for colleagues with hearing loss.',
        'Escort anyone unable to use stairs to the fire-rated Area of Refuge and notify responders.',
      ],
      question:
          'What is the safest place for a colleague unable to use stairs during a fire alarm?',
      options: <String>[
        'Inside a standard passenger elevator.',
        'Wait silently inside a washroom.',
        'Inside the designated Area of Refuge with warden/responder notification.',
      ],
      correctIndex: 2,
      explanation:
          'Fire-rated Areas of Refuge protect occupants while responders coordinate safe assisted evacuation.',
    ),
    _TrainingModule(
      id: 'mod-first-aid',
      title: 'First-Aid & AED Basics',
      duration: '5 min',
      level: 'Response',
      accent: AppTheme.safeGreen,
      icon: Icons.medical_services_outlined,
      summary:
          'Apply the DR. ABC primary survey and coordinate emergency medical help quickly.',
      lessons: <String>[
        'Check scene Danger before approaching electrical, chemical, or smoke hazards.',
        'Call emergency services on speakerphone immediately and send a runner to escort paramedics.',
        'Power on the nearest AED early — follow its voice prompts step by step.',
      ],
      question: 'What is the very first step in the DR. ABC primary survey?',
      options: <String>[
        'Check for Danger to ensure the scene is safe.',
        'Move the injured person to a chair.',
        'Give them water immediately.',
      ],
      correctIndex: 0,
      explanation:
          'Always verify the scene is safe so you do not become a second casualty.',
    ),
  ];

  final Map<String, int> _selectedAnswers = <String, int>{};

  Future<void> _completeModule(_TrainingModule module) async {
    await AppScope.of(context).completeTrainingModule(
      moduleId: module.id,
      title: module.title,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Completed training: ${module.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final total = _modules.length;
    final completed = controller.completedTrainingCount;
    final progress = total == 0 ? 0.0 : completed / total;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Training'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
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
                              Color(0xFF1E1B4B),
                              Color(0xFF312E81),
                            ]
                          : const <Color>[
                              Color(0xFF4338CA),
                              Color(0xFF6366F1),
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
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(30),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.school_rounded,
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
                                  'Office Safety Training Hub',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                Text(
                                  '$completed of $total modules completed · ~21 min total',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.white.withAlpha(226),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${(progress * 100).round()}%',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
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
                          backgroundColor: Colors.white.withAlpha(48),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SafetyQuizScreen(),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF3730A3),
                            minimumSize: const Size(0, 36),
                          ),
                          icon: const Icon(Icons.quiz_outlined, size: 16),
                          label: Text(
                            controller.bestQuizScore == null
                                ? 'Take 8-Question Quiz'
                                : 'Retake Quiz (Best ${controller.bestQuizScore}/8)',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ..._modules.map((module) {
                  final isDone = controller.isTrainingCompleted(module.id);
                  final selectedAnswer = _selectedAnswers[module.id];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _TrainingModuleCard(
                      module: module,
                      isCompleted: isDone,
                      selectedAnswer: selectedAnswer,
                      onSelectAnswer: (idx) {
                        setState(() => _selectedAnswers[module.id] = idx);
                      },
                      onComplete: () => _completeModule(module),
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
                          'Completed training modules are recorded offline inside your Decisions logbook for personal awareness.',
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

class _TrainingModuleCard extends StatelessWidget {
  const _TrainingModuleCard({
    required this.module,
    required this.isCompleted,
    required this.selectedAnswer,
    required this.onSelectAnswer,
    required this.onComplete,
  });

  final _TrainingModule module;
  final bool isCompleted;
  final int? selectedAnswer;
  final ValueChanged<int> onSelectAnswer;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = isCompleted ? AppTheme.safeGreen : module.accent;
    final isCorrect = selectedAnswer == module.correctIndex;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isCompleted
              ? AppTheme.safeGreen.withAlpha(isDark ? 105 : 65)
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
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
                        children: <Widget>[
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: accent.withAlpha(isDark ? 50 : 24),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isCompleted
                                  ? Icons.verified_rounded
                                  : module.icon,
                              color: accent,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  module.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${module.level} · ${module.duration}',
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
                          if (isCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.safeGreen
                                    .withAlpha(isDark ? 48 : 22),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Done',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: isDark
                                          ? const Color(0xFF86EFAC)
                                          : AppTheme.safeGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        module.summary,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 10),
                      ...module.lessons.map(
                        (lesson) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(top: 6),
                                decoration: BoxDecoration(
                                  color: module.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  lesson,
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
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withAlpha(110),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Quick Check: ${module.question}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            ...module.options.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final isSelected = selectedAnswer == idx;
                              final optionColor = !isSelected
                                  ? scheme.surface
                                  : (idx == module.correctIndex
                                      ? AppTheme.safeGreen
                                          .withAlpha(isDark ? 64 : 30)
                                      : AppTheme.alertCrimson
                                          .withAlpha(isDark ? 64 : 28));
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: InkWell(
                                  key: Key('quiz_${module.id}_opt_$idx'),
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => onSelectAnswer(idx),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: optionColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected
                                            ? (idx == module.correctIndex
                                                ? AppTheme.safeGreen
                                                : AppTheme.alertCrimson)
                                            : scheme.outlineVariant
                                                .withAlpha(140),
                                      ),
                                    ),
                                    child: Text(
                                      entry.value,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ),
                                ),
                              );
                            }),
                            if (selectedAnswer != null) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                isCorrect
                                    ? 'Correct! ${module.explanation}'
                                    : 'Not quite — ${module.explanation}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: isCorrect
                                          ? (isDark
                                              ? const Color(0xFF86EFAC)
                                              : AppTheme.safeGreen)
                                          : (isDark
                                              ? const Color(0xFFFCA5A5)
                                              : AppTheme.alertCrimson),
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: isCompleted
                            ? FilledButton.tonalIcon(
                                onPressed: null,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 36),
                                ),
                                icon: const Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                ),
                                label: const Text('Completed'),
                              )
                            : FilledButton.icon(
                                key: Key('complete_training_${module.id}'),
                                onPressed: onComplete,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 36),
                                ),
                                icon: const Icon(
                                  Icons.task_alt_rounded,
                                  size: 16,
                                ),
                                label: const Text('Mark Complete'),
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
    );
  }
}

class _TrainingModule {
  const _TrainingModule({
    required this.id,
    required this.title,
    required this.duration,
    required this.level,
    required this.accent,
    required this.icon,
    required this.summary,
    required this.lessons,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String title;
  final String duration;
  final String level;
  final Color accent;
  final IconData icon;
  final String summary;
  final List<String> lessons;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

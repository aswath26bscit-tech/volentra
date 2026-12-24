import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'exit_routes_screen.dart';
import 'fire_safety_screen.dart';

class SafetyQuizScreen extends StatefulWidget {
  const SafetyQuizScreen({super.key});

  @override
  State<SafetyQuizScreen> createState() => _SafetyQuizScreenState();
}

class _SafetyQuizScreenState extends State<SafetyQuizScreen> {
  static const List<_QuizQuestion> _questions = <_QuizQuestion>[
    _QuizQuestion(
      category: 'Fire Alarm',
      prompt: 'When a fire alarm sounds in the office, which exit should you avoid?',
      options: <String>[
        'The enclosed north stairwell.',
        'Passenger elevators and lifts.',
        'Your alternate stairwell exit.',
        'Ground-floor outward-opening doors.',
      ],
      correctIndex: 1,
      explanation:
          'Elevators can lose power, trap occupants, or open directly onto a smoke-filled fire floor.',
    ),
    _QuizQuestion(
      category: 'Door Safety',
      prompt: 'Before opening a closed office door during a fire alarm, what should you do?',
      options: <String>[
        'Kick it open quickly to clear smoke.',
        'Feel the door and handle with the back of your hand for heat.',
        'Wait for someone else to open it first.',
        'Lock it behind you once inside the corridor.',
      ],
      correctIndex: 1,
      explanation:
          'Using the back of your hand checks for heat safely. If hot, keep the door shut and use your alternate route.',
    ),
    _QuizQuestion(
      category: 'Smoke',
      prompt: 'If light smoke begins filling an office hallway, how should you move?',
      options: <String>[
        'Run upright as fast as possible.',
        'Stay low on hands and knees beneath the smoke layer.',
        'Stand still inside the elevator lobby.',
        'Break the nearest exterior glass window.',
      ],
      correctIndex: 1,
      explanation:
          'Heat and toxic gases rise toward the ceiling, leaving cooler, clearer air closest to the floor.',
    ),
    _QuizQuestion(
      category: 'Extinguishers',
      prompt: 'In the P.A.S.S. fire extinguisher method, what does the "A" stand for?',
      options: <String>[
        'Alert the floor warden.',
        'Activate the sprinkler valve.',
        'Aim low at the base of the fire.',
        'Assemble at the courtyard.',
      ],
      correctIndex: 2,
      explanation:
          'Pull the pin, Aim low at the base of the flames, Squeeze the lever, and Sweep side to side.',
    ),
    _QuizQuestion(
      category: 'Earthquake',
      prompt: 'What is the safest immediate action during strong earthquake shaking indoors?',
      options: <String>[
        'Drop, Cover under a sturdy desk, and Hold On.',
        'Sprint down the nearest stairwell immediately.',
        'Stand directly beside exterior glass windows.',
        'Ride the elevator down to the lobby.',
      ],
      correctIndex: 0,
      explanation:
          'Most injuries happen when people run during active shaking or stand near falling objects and glass.',
    ),
    _QuizQuestion(
      category: 'Accessibility',
      prompt: 'Where should a colleague unable to use stairs wait during a fire evacuation?',
      options: <String>[
        'Inside a standard passenger elevator.',
        'In an unlocked washroom stall.',
        'At the fire-rated Area of Refuge while notifying the warden/responders.',
        'At their desk until the alarm stops.',
      ],
      correctIndex: 2,
      explanation:
          'Fire-rated Areas of Refuge provide protected waiting space and intercom access for assisted rescue.',
    ),
    _QuizQuestion(
      category: 'Assembly',
      prompt: 'When may employees re-enter the building after an evacuation?',
      options: <String>[
        'As soon as the alarm horn goes quiet.',
        'After checking if other people are walking inside.',
        'Only after emergency responders or authorized safety leads issue All-Clear.',
        'Five minutes after reaching the parking lot.',
      ],
      correctIndex: 2,
      explanation:
          'A quiet alarm does not mean hazards are gone. Always wait for official responder clearance.',
    ),
    _QuizQuestion(
      category: 'First Aid',
      prompt: 'In the DR. ABC first-aid primary survey, what should you check first?',
      options: <String>[
        'Danger — verify the scene is safe before approaching.',
        'Offer water and help the person stand.',
        'Move the person into a rolling office chair.',
        'Apply ice directly onto any burn.',
      ],
      correctIndex: 0,
      explanation:
          'Always check for active danger (fire, smoke, electrical hazards) so you do not become a second casualty.',
    ),
  ];

  int _currentIndex = 0;
  int _score = 0;
  bool _finished = false;
  final Map<int, int> _answers = <int, int>{};

  void _selectOption(int optionIndex) {
    if (_answers.containsKey(_currentIndex)) {
      return;
    }
    final question = _questions[_currentIndex];
    setState(() {
      _answers[_currentIndex] = optionIndex;
      if (optionIndex == question.correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex++);
      return;
    }
    setState(() => _finished = true);
    await AppScope.of(context).recordQuizAttempt(
      score: _score,
      total: _questions.length,
    );
  }

  void _retakeQuiz() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _finished = false;
      _answers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final bestScore = controller.bestQuizScore;
    final total = _questions.length;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Awareness Quiz'),
        actions: <Widget>[
          if (bestScore != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Best $bestScore/$total',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: _finished
                ? _QuizResultsView(
                    score: _score,
                    total: total,
                    bestScore: bestScore ?? _score,
                    questions: _questions,
                    answers: _answers,
                    onRetake: _retakeQuiz,
                    onOpenFireSafety: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FireSafetyScreen(),
                        ),
                      );
                    },
                    onOpenMap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ExitRoutesScreen(),
                        ),
                      );
                    },
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? const <Color>[
                                    Color(0xFF0D2F32),
                                    Color(0xFF134E4A),
                                  ]
                                : const <Color>[
                                    AppTheme.seedPrimary,
                                    Color(0xFF115E59),
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    'Question ${_currentIndex + 1} of $total',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(30),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Score: $_score',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: (_currentIndex + 1) / total,
                                minHeight: 7,
                                backgroundColor: Colors.white.withAlpha(46),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF5EEAD4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _QuestionCard(
                        question: _questions[_currentIndex],
                        selectedOption: _answers[_currentIndex],
                        onSelect: _selectOption,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const Key('quiz_next_button'),
                        onPressed: _answers.containsKey(_currentIndex)
                            ? _nextQuestion
                            : null,
                        icon: Icon(
                          _currentIndex >= total - 1
                              ? Icons.emoji_events_outlined
                              : Icons.arrow_forward_rounded,
                        ),
                        label: Text(
                          _currentIndex >= total - 1
                              ? 'View Results'
                              : 'Next Question',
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

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.selectedOption,
    required this.onSelect,
  });

  final _QuizQuestion question;
  final int? selectedOption;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final answered = selectedOption != null;
    final isCorrect = selectedOption == question.correctIndex;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                question.category.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: 16),
            ...question.options.asMap().entries.map((entry) {
              final idx = entry.key;
              final isSelected = selectedOption == idx;
              final isRightAnswer = idx == question.correctIndex;

              Color bg = scheme.surface;
              Color border = scheme.outlineVariant.withAlpha(isDark ? 120 : 180);
              IconData? trailingIcon;
              Color? iconColor;

              if (answered) {
                if (isRightAnswer) {
                  bg = AppTheme.safeGreen.withAlpha(isDark ? 56 : 24);
                  border = AppTheme.safeGreen;
                  trailingIcon = Icons.check_circle_rounded;
                  iconColor = AppTheme.safeGreen;
                } else if (isSelected) {
                  bg = AppTheme.alertCrimson.withAlpha(isDark ? 56 : 24);
                  border = AppTheme.alertCrimson;
                  trailingIcon = Icons.cancel_rounded;
                  iconColor = AppTheme.alertCrimson;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  key: Key('quiz_option_$idx'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: answered ? null : () => onSelect(idx),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: border,
                        width: (isSelected || (answered && isRightAnswer))
                            ? 1.6
                            : 1,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              String.fromCharCode(65 + idx),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(height: 1.35),
                          ),
                        ),
                        if (trailingIcon != null) ...<Widget>[
                          const SizedBox(width: 8),
                          Icon(trailingIcon, color: iconColor, size: 20),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
            if (answered) ...<Widget>[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isCorrect
                          ? AppTheme.safeGreen
                          : AppTheme.alertCrimson)
                      .withAlpha(isDark ? 38 : 16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      isCorrect
                          ? Icons.verified_rounded
                          : Icons.info_outline_rounded,
                      size: 19,
                      color: isCorrect
                          ? AppTheme.safeGreen
                          : AppTheme.alertCrimson,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${isCorrect ? 'Correct! ' : 'Incorrect. '}${question.explanation}',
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
          ],
        ),
      ),
    );
  }
}

class _QuizResultsView extends StatelessWidget {
  const _QuizResultsView({
    required this.score,
    required this.total,
    required this.bestScore,
    required this.questions,
    required this.answers,
    required this.onRetake,
    required this.onOpenFireSafety,
    required this.onOpenMap,
  });

  final int score;
  final int total;
  final int bestScore;
  final List<_QuizQuestion> questions;
  final Map<int, int> answers;
  final VoidCallback onRetake;
  final VoidCallback onOpenFireSafety;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : ((score / total) * 100).round();
    final passed = percent >= 75;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: passed
                  ? const <Color>[Color(0xFF15803D), Color(0xFF16A34A)]
                  : const <Color>[Color(0xFFB45309), Color(0xFFD97706)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: <Widget>[
              Icon(
                passed ? Icons.emoji_events_rounded : Icons.school_rounded,
                size: 52,
                color: Colors.white,
              ),
              const SizedBox(height: 10),
              Text(
                passed ? 'Safety Ready!' : 'Keep Practicing',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'You scored $score out of $total ($percent%) · Best: $bestScore/$total',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withAlpha(230),
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    key: const Key('retake_quiz_button'),
                    onPressed: onRetake,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: passed
                          ? const Color(0xFF166534)
                          : const Color(0xFF92400E),
                    ),
                    icon: const Icon(Icons.replay_rounded, size: 17),
                    label: const Text('Retake Quiz'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onOpenFireSafety,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withAlpha(180)),
                    ),
                    icon: const Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                    ),
                    label: const Text('Fire Rules'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onOpenMap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withAlpha(180)),
                    ),
                    icon: const Icon(Icons.map_outlined, size: 16),
                    label: const Text('Exit Map'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Answer Review',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        ...questions.asMap().entries.map((entry) {
          final idx = entry.key;
          final q = entry.value;
          final picked = answers[idx];
          final correct = picked == q.correctIndex;
          final accent = correct ? AppTheme.safeGreen : AppTheme.alertCrimson;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              color: scheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: accent.withAlpha(isDark ? 95 : 55)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          correct
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          size: 18,
                          color: accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${idx + 1}. ${q.prompt}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Correct answer: ${q.options[q.correctIndex]}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : AppTheme.safeGreen,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      q.explanation,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _QuizQuestion {
  const _QuizQuestion({
    required this.category,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String category;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/decision_record_tile.dart';
import '../widgets/section_header.dart';
import 'emergency_history_screen.dart';
import 'safety_quiz_screen.dart';
import 'safety_training_screen.dart';

class DecisionsScreen extends StatelessWidget {
  const DecisionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final historyCount = controller.emergencyHistory.length;
    final bestQuiz = controller.bestQuizScore;

    return Scaffold(
      appBar: AppBar(title: const Text('Decisions')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SectionHeader(title: 'Scenarios & Decision Logbook'),
                const SizedBox(height: 12),
                _HubLinkCard(
                  cardKey: const Key('open_emergency_history_card'),
                  icon: Icons.history_edu_rounded,
                  accent: AppTheme.seedPrimary,
                  title: 'Emergency History Record',
                  subtitle:
                      '$historyCount event${historyCount == 1 ? '' : 's'} logged · Drills, incidents & response times',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EmergencyHistoryScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _HubLinkCard(
                  cardKey: const Key('open_safety_quiz_from_decisions'),
                  icon: Icons.quiz_outlined,
                  accent: AppTheme.warningAmber,
                  title: 'Safety Awareness Quiz',
                  subtitle: bestQuiz == null
                      ? '8-question check covering alarms, smoke, first aid & exits'
                      : 'Best score: $bestQuiz/8 · Tap to retake',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SafetyQuizScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _HubLinkCard(
                  icon: Icons.school_rounded,
                  accent: const Color(0xFF6366F1),
                  title: 'Safety Training Modules',
                  subtitle:
                      '${controller.completedTrainingCount}/5 completed · Short quizzes & completion log',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SafetyTrainingScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: 'Saved Activity Log',
                  trailing: Text(
                    '${controller.decisions.length} records',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(height: 10),
                if (controller.decisions.isEmpty)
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
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            Icons.history_toggle_off_rounded,
                            size: 38,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No activity records yet',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Review guides, take the Safety Awareness Quiz, or log an emergency event to build your personal record here.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...controller.decisions.map(
                    (record) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DecisionRecordTile.fromRecord(record),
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

class _HubLinkCard extends StatelessWidget {
  const _HubLinkCard({
    this.cardKey,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Key? cardKey;
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: accent.withAlpha(isDark ? 34 : 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: accent.withAlpha(isDark ? 105 : 65)),
      ),
      child: InkWell(
        key: cardKey,
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withAlpha(isDark ? 58 : 26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

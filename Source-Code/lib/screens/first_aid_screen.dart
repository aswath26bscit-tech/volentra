import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'guide_detail_screen.dart';

class FirstAidScreen extends StatefulWidget {
  const FirstAidScreen({super.key});

  @override
  State<FirstAidScreen> createState() => _FirstAidScreenState();
}

class _FirstAidScreenState extends State<FirstAidScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const List<_SurveyStep> _drAbcSteps = <_SurveyStep>[
    _SurveyStep(
      code: 'D',
      title: 'Danger',
      detail: 'Check for fire, smoke, electricity, or traffic before approaching.',
      accent: AppTheme.alertCrimson,
    ),
    _SurveyStep(
      code: 'R',
      title: 'Response',
      detail: 'Tap shoulders and ask loudly: "Are you okay?" Call for help if unresponsive.',
      accent: Color(0xFFEA580C),
    ),
    _SurveyStep(
      code: 'A',
      title: 'Airway',
      detail: 'Ensure the airway is clear. Tilt head gently only if no spine trauma is suspected.',
      accent: AppTheme.warningAmber,
    ),
    _SurveyStep(
      code: 'B',
      title: 'Breathing',
      detail: 'Look and listen for normal breathing for up to 10 seconds.',
      accent: Color(0xFF0284C7),
    ),
    _SurveyStep(
      code: 'C',
      title: 'Circulation',
      detail: 'Control heavy bleeding. If unresponsive and not breathing normally, start CPR & call for AED.',
      accent: AppTheme.safeGreen,
    ),
  ];

  static const List<_FirstAidTopic> _topics = <_FirstAidTopic>[
    _FirstAidTopic(
      title: 'Bleeding & Cuts',
      badge: 'Urgent',
      accent: AppTheme.alertCrimson,
      icon: Icons.healing_rounded,
      steps: <String>[
        'Put on disposable gloves from the first-aid kit if available.',
        'Apply firm, direct pressure with a sterile gauze pad or clean cloth.',
        'Keep pressure steady — add extra pads on top rather than removing soaked ones.',
        'Call emergency services for deep wounds, spurting blood, or bleeding that will not stop.',
      ],
    ),
    _FirstAidTopic(
      title: 'Minor & Major Burns',
      badge: 'Common',
      accent: Color(0xFFEA580C),
      icon: Icons.local_fire_department_outlined,
      steps: <String>[
        'Move away from the heat source and remove loose watches or jewelry near the burn.',
        'Cool the burn gently under cool (not ice-cold) running water for 10–20 minutes.',
        'Cover loosely with clean non-stick dressing or sterile cling wrap.',
        'Seek emergency care for large, deep, facial, chemical, or electrical burns.',
      ],
    ),
    _FirstAidTopic(
      title: 'Choking (Conscious Adult)',
      badge: 'Critical',
      accent: AppTheme.alertCrimson,
      icon: Icons.air_rounded,
      steps: <String>[
        'Ask: "Are you choking?" Encourage coughing if the person can speak or cough forcefully.',
        'If they cannot breathe, speak, or cough, call for emergency help immediately.',
        'Trained responders should deliver 5 firm back blows followed by 5 abdominal thrusts.',
        'If the person becomes unresponsive, lower them safely and begin CPR while summoning an AED.',
      ],
    ),
    _FirstAidTopic(
      title: 'Fainting & Dizziness',
      badge: 'Common',
      accent: Color(0xFF0284C7),
      icon: Icons.airline_seat_flat_outlined,
      steps: <String>[
        'Help the person lie flat on their back in a cool, clear space away from crowds.',
        'Elevate the legs slightly (about 30 cm / 12 in) if there is no injury.',
        'Loosen tight collars or belts and ensure fresh airflow.',
        'Call emergency services if they do not recover quickly, feel chest pain, or hit their head.',
      ],
    ),
    _FirstAidTopic(
      title: 'Sprains, Strains & Falls',
      badge: 'Office',
      accent: AppTheme.warningAmber,
      icon: Icons.accessibility_new_rounded,
      steps: <String>[
        'Keep the injured person still — do not move them if head, neck, or back trauma is suspected.',
        'Rest and immobilize the injured limb comfortably.',
        'Apply a wrapped cold pack for up to 15–20 minutes at a time.',
        'Arrange medical evaluation for severe swelling, deformity, or inability to bear weight.',
      ],
    ),
    _FirstAidTopic(
      title: 'Cardiac Arrest & AED Use',
      badge: 'Critical',
      accent: AppTheme.safeGreen,
      icon: Icons.monitor_heart_outlined,
      steps: <String>[
        'Call your local emergency number on speakerphone immediately.',
        'Send a colleague to bring the nearest AED and another to escort paramedics from the lobby.',
        'Start firm chest compressions in the center of the chest if trained and person is unresponsive without normal breathing.',
        'Power on the AED and follow its voice and visual prompts immediately.',
      ],
    ),
  ];

  static const List<_KitLocation> _kitLocations = <_KitLocation>[
    _KitLocation(
      title: 'North Corridor Cabinet',
      detail: 'Floor 4 · Outside Conference Room 4B (Kit + AED)',
      icon: Icons.medical_services_rounded,
      accent: AppTheme.safeGreen,
    ),
    _KitLocation(
      title: 'Main Lobby Reception',
      detail: 'Ground Floor · Behind Security Desk (Kit + AED)',
      icon: Icons.monitor_heart_rounded,
      accent: Color(0xFF0284C7),
    ),
    _KitLocation(
      title: 'Breakroom Pantry Wall',
      detail: 'Floor 4 East · Burn gel, eyewash, and bandages',
      icon: Icons.healing_outlined,
      accent: AppTheme.warningAmber,
    ),
  ];

  static const List<String> _avoidList = <String>[
    'Do not move someone with suspected neck, spine, or head trauma unless facing immediate danger.',
    'Do not apply ice, butter, toothpaste, or greasy ointments to burns.',
    'Do not give food, water, or unprescribed medication to an unresponsive or drowsy person.',
    'Do not remove embedded objects from wounds — stabilize around them and call responders.',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final emergencyNumber = controller.profile.emergencyNumber.trim();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final normalized = _query.trim().toLowerCase();

    final filteredTopics = _topics.where((topic) {
      if (normalized.isEmpty) {
        return true;
      }
      if (topic.title.toLowerCase().contains(normalized) ||
          topic.badge.toLowerCase().contains(normalized)) {
        return true;
      }
      return topic.steps.any((step) => step.toLowerCase().contains(normalized));
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('First-Aid Safety Info'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const GuideDetailScreen(guideId: 'guide-medical'),
                ),
              );
            },
            icon: const Icon(Icons.menu_book_rounded, size: 17),
            label: const Text('Guide'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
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
                          ? const <Color>[Color(0xFF052E16), Color(0xFF14532D)]
                          : const <Color>[Color(0xFF15803D), Color(0xFF16A34A)],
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
                              Icons.medical_services_rounded,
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
                                  'Quick First-Aid Reference',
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
                                  'Call emergency responders early and act only within your training.',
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
                            onPressed: () => _copyNumber(
                              emergencyNumber.isEmpty ? '112' : emergencyNumber,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF166534),
                              minimumSize: const Size(0, 36),
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 15),
                            label: Text(
                              emergencyNumber.isEmpty
                                  ? 'Copy 112 (Emergency)'
                                  : 'Copy $emergencyNumber',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'DR. ABC Primary Survey'),
                const SizedBox(height: 10),
                ..._drAbcSteps.map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _DrAbcTile(step: step),
                  ),
                ),
                const SizedBox(height: 18),
                const SectionHeader(title: 'Common Office Emergencies'),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('first_aid_search_field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search first aid (e.g. burns, choking, AED)',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                if (filteredTopics.isEmpty)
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
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: <Widget>[
                          Text(
                            'No matching first-aid topics',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.tonal(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            child: const Text('Clear search'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filteredTopics.map(
                    (topic) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FirstAidTopicCard(topic: topic),
                    ),
                  ),
                const SizedBox(height: 18),
                const SectionHeader(title: 'First-Aid Kit & AED Locations'),
                const SizedBox(height: 10),
                ..._kitLocations.map(
                  (loc) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      color: scheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: scheme.outlineVariant
                              .withAlpha(isDark ? 120 : 180),
                        ),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: loc.accent.withAlpha(isDark ? 48 : 22),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(loc.icon, color: loc.accent, size: 20),
                        ),
                        title: Text(
                          loc.title,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        subtitle: Text(
                          loc.detail,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: AppTheme.alertCrimson.withAlpha(isDark ? 32 : 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: AppTheme.alertCrimson.withAlpha(isDark ? 95 : 55),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.block_rounded,
                              size: 19,
                              color: isDark
                                  ? const Color(0xFFFCA5A5)
                                  : AppTheme.alertCrimson,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Important: What Not to Do',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? const Color(0xFFFCA5A5)
                                        : AppTheme.alertCrimson,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ..._avoidList.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 15,
                                    color: isDark
                                        ? const Color(0xFFFCA5A5)
                                        : AppTheme.alertCrimson,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(height: 1.4),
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
                          'This guide provides general first-aid awareness only and does not replace certified training or professional medical advice.',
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

class _DrAbcTile extends StatelessWidget {
  const _DrAbcTile({required this.step});

  final _SurveyStep step;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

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
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: step.accent.withAlpha(isDark ? 52 : 24),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Text(
                  step.code,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: step.accent,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    step.title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    step.detail,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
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

class _FirstAidTopicCard extends StatelessWidget {
  const _FirstAidTopicCard({required this.topic});

  final _FirstAidTopic topic;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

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
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(width: 4, color: topic.accent),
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
                              color: topic.accent.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              topic.icon,
                              color: topic.accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              topic.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: topic.accent.withAlpha(isDark ? 48 : 20),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              topic.badge,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: topic.accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...topic.steps.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                width: 18,
                                height: 18,
                                margin: const EdgeInsets.only(top: 1),
                                decoration: BoxDecoration(
                                  color: topic.accent.withAlpha(30),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${entry.key + 1}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: topic.accent,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.value,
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

class _SurveyStep {
  const _SurveyStep({
    required this.code,
    required this.title,
    required this.detail,
    required this.accent,
  });

  final String code;
  final String title;
  final String detail;
  final Color accent;
}

class _FirstAidTopic {
  const _FirstAidTopic({
    required this.title,
    required this.badge,
    required this.accent,
    required this.icon,
    required this.steps,
  });

  final String title;
  final String badge;
  final Color accent;
  final IconData icon;
  final List<String> steps;
}

class _KitLocation {
  const _KitLocation({
    required this.title,
    required this.detail,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String detail;
  final IconData icon;
  final Color accent;
}

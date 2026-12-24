import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'emergency_contacts_screen.dart';
import 'exit_routes_screen.dart';
import 'guide_detail_screen.dart';

enum _SupportCategory {
  all('All'),
  mobility('Mobility'),
  visual('Visual'),
  hearing('Hearing'),
  sensory('Sensory'),
  temporary('Temporary');

  const _SupportCategory(this.label);
  final String label;
}

class AccessibilitySupportScreen extends StatefulWidget {
  const AccessibilitySupportScreen({super.key});

  @override
  State<AccessibilitySupportScreen> createState() =>
      _AccessibilitySupportScreenState();
}

class _AccessibilitySupportScreenState
    extends State<AccessibilitySupportScreen> {
  _SupportCategory _selectedCategory = _SupportCategory.all;
  final Set<String> _checkedBuddyItems = <String>{};

  static const List<_SupportGuide> _guides = <_SupportGuide>[
    _SupportGuide(
      id: 'sup-mobility',
      category: _SupportCategory.mobility,
      title: 'Mobility Impairments & Wheelchair Users',
      subtitle: 'Step-free refuge coordination & respectful assistance',
      accent: Color(0xFF0284C7),
      icon: Icons.accessible_forward_rounded,
      doSteps: <String>[
        'Ask the person directly how best to assist before touching wheelchairs, walkers, or crutches.',
        'On upper floors, move together to the fire-rated Area of Refuge beside Stairwell A.',
        'Use the refuge intercom or phone to report exact floor, stairwell, and headcount to responders.',
        'Keep the refuge landing clear so other evacuees can continue descending safely.',
      ],
      avoidNote:
          'Never use passenger elevators during fire/smoke alarms, and never attempt an untrained carry down stairs.',
    ),
    _SupportGuide(
      id: 'sup-visual',
      category: _SupportCategory.visual,
      title: 'Visual Impairments & Low Vision',
      subtitle: 'Sighted-guide technique & calm verbal orientation',
      accent: AppTheme.seedPrimary,
      icon: Icons.visibility_off_outlined,
      doSteps: <String>[
        'Announce who you are, state what is happening clearly, and ask before offering physical guidance.',
        'Offer your elbow so the person can hold lightly above it and walk half a step behind you.',
        'Call out stairs (up/down), door swings, landings, and any floor obstacles ahead.',
        'Allow service animals to remain with their handler unless unsafe.',
      ],
      avoidNote:
          'Do not grab the person\'s arm, cane, or guide dog harness, and do not leave them alone in an unfamiliar area.',
    ),
    _SupportGuide(
      id: 'sup-hearing',
      category: _SupportCategory.hearing,
      title: 'Deaf & Hard-of-Hearing Support',
      subtitle: 'Visual alerts, clear communication & face-to-face checks',
      accent: AppTheme.warningAmber,
      icon: Icons.hearing_disabled_rounded,
      doSteps: <String>[
        'Gain attention with a gentle tap on the shoulder, wave, or flickering room lights.',
        'Face the person clearly so they can read facial cues or lip-read, and use short written or phone text notes.',
        'Verify visual strobe alarms are noticed, especially inside quiet booths or restrooms.',
        'Send a quick text confirmation when reaching the outdoor assembly point.',
      ],
      avoidNote:
          'Do not rely solely on voice intercoms or assume someone heard the audible alarm from another room.',
    ),
    _SupportGuide(
      id: 'sup-sensory',
      category: _SupportCategory.sensory,
      title: 'Cognitive, Sensory & Neurodivergent Needs',
      subtitle: 'Calm phrasing, reduced overwhelm & steady pacing',
      accent: Color(0xFF7C3AED),
      icon: Icons.psychology_outlined,
      doSteps: <String>[
        'Speak in a calm, reassuring voice using short, concrete one-step instructions.',
        'Offer a quieter edge of the corridor or headphones if loud sirens cause distress.',
        'Give brief processing time and keep the evacuation route predictable and steady.',
        'Reunite at the quieter side of the assembly zone away from crowds and flashing lights.',
      ],
      avoidNote:
          'Do not shout, rush aggressively, or crowd around someone who appears overwhelmed or frozen.',
    ),
    _SupportGuide(
      id: 'sup-temp',
      category: _SupportCategory.temporary,
      title: 'Temporary Injuries, Pregnancy & Visitors',
      subtitle: 'Short-term support & guiding unfamiliar guests',
      accent: AppTheme.safeGreen,
      icon: Icons.elderly_rounded,
      doSteps: <String>[
        'Check in early with colleagues using boots, slings, crutches, or recovering from surgery.',
        'Use the right-hand stairwell handrail and allow a slower, steady pace with a buddy trailing behind.',
        'Host employees should personally escort visitors and contractors unfamiliar with exit signs.',
        'Offer seating at the covered South Pavilion (Zone C) assembly point if needed.',
      ],
      avoidNote:
          'Do not forget temporary visitors inside conference rooms, lounges, or reception waiting areas.',
    ),
  ];

  static const List<_BuddyCheckItem> _buddyItems = <_BuddyCheckItem>[
    _BuddyCheckItem(
      id: 'buddy-primary',
      title: 'Confirm a primary and backup evacuation buddy',
      detail: 'Ensure coverage during vacations, remote days, or shifts.',
    ),
    _BuddyCheckItem(
      id: 'buddy-refuge',
      title: 'Walk to the nearest Area of Refuge & test intercom',
      detail: 'Know exactly where step-free fire-rated landings are located.',
    ),
    _BuddyCheckItem(
      id: 'buddy-alerts',
      title: 'Set up preferred alert method (visual / text / tap)',
      detail: 'Agree on how to notify each other if sirens or lights go off.',
    ),
    _BuddyCheckItem(
      id: 'buddy-warden',
      title: 'Share Personal Evacuation Plan (PEEP) with floor warden',
      detail: 'Update warden contact details whenever office seating changes.',
    ),
  ];

  Future<void> _copyNumber(String number) async {
    await Clipboard.setData(ClipboardData(text: number));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied emergency number: $number')),
    );
  }

  void _toggleBuddyItem(String id) {
    setState(() {
      if (_checkedBuddyItems.contains(id)) {
        _checkedBuddyItems.remove(id);
      } else {
        _checkedBuddyItems.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final emergencyNumber = controller.profile.emergencyNumber.trim();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final filteredGuides = _selectedCategory == _SupportCategory.all
        ? _guides
        : _guides
            .where((guide) => guide.category == _selectedCategory)
            .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accessibility Support'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const GuideDetailScreen(guideId: 'guide-mobility'),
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
                          ? const <Color>[Color(0xFF0C4A6E), Color(0xFF075985)]
                          : const <Color>[Color(0xFF0369A1), Color(0xFF0284C7)],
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
                              Icons.accessible_forward_rounded,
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
                                  'Inclusive Evacuation Support',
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
                                  'Respectful assistance steps for mobility, vision, hearing, sensory, and visitor needs.',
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
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          FilledButton.tonalIcon(
                            key: const Key('open_refuge_map_button'),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const ExitRoutesScreen(
                                    initialRoute: ExitRouteOption.refuge,
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF075985),
                              minimumSize: const Size(0, 36),
                            ),
                            icon: const Icon(Icons.map_outlined, size: 16),
                            label: const Text('Area of Refuge Map'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const EmergencyContactsScreen(),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withAlpha(175),
                              ),
                              minimumSize: const Size(0, 36),
                            ),
                            icon: const Icon(Icons.phone_in_talk_rounded, size: 15),
                            label: Text(
                              emergencyNumber.isEmpty
                                  ? 'Emergency Contacts'
                                  : 'Contacts ($emergencyNumber)',
                            ),
                          ),
                          if (emergencyNumber.isNotEmpty)
                            OutlinedButton.icon(
                              onPressed: () => _copyNumber(emergencyNumber),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.white.withAlpha(175),
                                ),
                                minimumSize: const Size(0, 36),
                              ),
                              icon: const Icon(Icons.copy_rounded, size: 15),
                              label: const Text('Copy #'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SectionHeader(title: 'Support Instructions by Need'),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _SupportCategory.values.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          key: Key('support_filter_${category.name}'),
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (_) {
                            setState(() => _selectedCategory = category);
                          },
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
                const SizedBox(height: 12),
                ...filteredGuides.map(
                  (guide) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SupportGuideCard(guide: guide),
                  ),
                ),
                const SizedBox(height: 10),
                SectionHeader(
                  title: 'Buddy & PEEP Readiness Check',
                  trailing: Text(
                    '${_checkedBuddyItems.length}/${_buddyItems.length} checked',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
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
                  child: Column(
                    children: _buddyItems.asMap().entries.map((entry) {
                      final item = entry.value;
                      final checked = _checkedBuddyItems.contains(item.id);
                      final isLast = entry.key == _buddyItems.length - 1;
                      return Column(
                        children: <Widget>[
                          CheckboxListTile(
                            key: Key('buddy_check_${item.id}'),
                            value: checked,
                            onChanged: (_) => _toggleBuddyItem(item.id),
                            title: Text(
                              item.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    decoration: checked
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                            ),
                            subtitle: Text(
                              item.detail,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          if (!isLast)
                            Divider(
                              height: 1,
                              color: scheme.outlineVariant.withAlpha(110),
                            ),
                        ],
                      );
                    }).toList(growable: false),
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
                          'Golden Rule: Always ask the person directly how they want to be assisted — never assume or move essential mobility aids without consent.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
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

class _SupportGuideCard extends StatelessWidget {
  const _SupportGuideCard({required this.guide});

  final _SupportGuide guide;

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
              Container(width: 4, color: guide.accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: guide.accent.withAlpha(isDark ? 50 : 22),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              guide.icon,
                              color: guide.accent,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  guide.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  guide.subtitle,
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
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...guide.doSteps.map(
                        (step) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 16,
                                  color: guide.accent,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  step,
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
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color:
                              AppTheme.alertCrimson.withAlpha(isDark ? 34 : 16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              Icons.block_rounded,
                              size: 16,
                              color: isDark
                                  ? const Color(0xFFFCA5A5)
                                  : AppTheme.alertCrimson,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Avoid: ${guide.avoidNote}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportGuide {
  const _SupportGuide({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.icon,
    required this.doSteps,
    required this.avoidNote,
  });

  final String id;
  final _SupportCategory category;
  final String title;
  final String subtitle;
  final Color accent;
  final IconData icon;
  final List<String> doSteps;
  final String avoidNote;
}

class _BuddyCheckItem {
  const _BuddyCheckItem({
    required this.id,
    required this.title,
    required this.detail,
  });

  final String id;
  final String title;
  final String detail;
}

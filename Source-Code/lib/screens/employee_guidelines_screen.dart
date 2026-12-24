import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';

enum _GuidelineCategory {
  all('All'),
  evacuation('Evacuation'),
  fireElectrical('Fire & Power'),
  accessibility('Accessibility'),
  reporting('Reporting'),
  workplace('Workspace'),
  health('First Aid');

  const _GuidelineCategory(this.label);
  final String label;
}

class EmployeeGuidelinesScreen extends StatefulWidget {
  const EmployeeGuidelinesScreen({super.key});

  @override
  State<EmployeeGuidelinesScreen> createState() =>
      _EmployeeGuidelinesScreenState();
}

class _EmployeeGuidelinesScreenState extends State<EmployeeGuidelinesScreen> {
  final TextEditingController _searchController = TextEditingController();
  _GuidelineCategory _selectedCategory = _GuidelineCategory.all;
  String _query = '';

  static const List<_GuidelineSection> _sections = <_GuidelineSection>[
    _GuidelineSection(
      id: 'evac-conduct',
      category: _GuidelineCategory.evacuation,
      title: 'Evacuation & Alarm Conduct',
      summary:
          'Standard expectations for every employee the moment an office alarm activates.',
      icon: Icons.directions_run_rounded,
      accent: AppTheme.alertCrimson,
      rules: <String>[
        'Treat every alarm as a real emergency unless an official drill notice says otherwise.',
        'Stop work immediately and leave laptops, backpacks, and non-essential items behind.',
        'Walk briskly in single file down the right side of stairwells while holding the handrail.',
        'Never use elevators or re-enter the building until emergency responders give the all-clear.',
        'Check in promptly with your floor warden at the outdoor assembly point.',
      ],
    ),
    _GuidelineSection(
      id: 'fire-electrical',
      category: _GuidelineCategory.fireElectrical,
      title: 'Fire & Electrical Safety',
      summary:
          'Daily office habits that prevent electrical hazards and keep fire protection working.',
      icon: Icons.electrical_services_rounded,
      accent: AppTheme.warningAmber,
      rules: <String>[
        'Never prop open fire-rated stairwell or corridor doors.',
        'Do not daisy-chain power strips, overload outlets, or use damaged charging cables.',
        'Keep at least 1 m (3 ft) clearance around electrical panels, fire extinguishers, and exit doors.',
        'Never hang decorations or stack boxes near ceiling sprinkler heads.',
        'Report warm outlets, burning smells, or flickering fixtures to Facilities immediately.',
      ],
    ),
    _GuidelineSection(
      id: 'accessibility-visitors',
      category: _GuidelineCategory.accessibility,
      title: 'Visitor & Accessibility Support',
      summary:
          'Ensure guests, contractors, and colleagues needing assistance evacuate safely.',
      icon: Icons.accessible_forward_rounded,
      accent: Color(0xFF0284C7),
      rules: <String>[
        'Host employees are responsible for guiding their visitors and contractors to the nearest exit.',
        'Always ask before touching wheelchairs, canes, or personal mobility aids.',
        'Use clear visual signals or a gentle shoulder tap to alert colleagues with hearing loss.',
        'Escort colleagues unable to descend stairs to the designated Area of Refuge and notify responders.',
      ],
    ),
    _GuidelineSection(
      id: 'hazard-reporting',
      category: _GuidelineCategory.reporting,
      title: 'Hazard & Incident Reporting',
      summary:
          'Flag safety issues early before they slow down evacuation or cause injury.',
      icon: Icons.report_problem_outlined,
      accent: Color(0xFFEA580C),
      rules: <String>[
        'Report blocked hallways, locked exit doors, or unlit EXIT signage immediately.',
        'Mark spills or wet lobby floors with a caution sign and alert housekeeping/facilities.',
        'Report any near-miss, smoke odor, gas smell, or suspicious unattended item to Security.',
        'Share exact floor, wing, and room details so responders reach the spot quickly.',
      ],
    ),
    _GuidelineSection(
      id: 'workspace-readiness',
      category: _GuidelineCategory.workplace,
      title: 'Workspace Housekeeping & Clear Aisles',
      summary:
          'Prevent trips, falls, and obstructions along everyday office walkways.',
      icon: Icons.desk_outlined,
      accent: AppTheme.seedPrimary,
      rules: <String>[
        'Keep desk walkways, conference exits, and aisles free of bags, boxes, and loose cables.',
        'Push chairs under desks and close filing cabinet drawers when not in use.',
        'Store heavy supplies on lower shelves away from emergency egress paths.',
        'Use approved step-stools instead of rolling office chairs when reaching high cabinets.',
      ],
    ),
    _GuidelineSection(
      id: 'health-first-aid',
      category: _GuidelineCategory.health,
      title: 'First Aid & Medical Readiness',
      summary:
          'Simple steps to support injured or unwell coworkers until paramedics arrive.',
      icon: Icons.medical_services_outlined,
      accent: AppTheme.safeGreen,
      rules: <String>[
        'Know the location of your floor\'s first-aid kit and Automated External Defibrillator (AED).',
        'Check scene safety before approaching electrical, chemical, or smoke hazards.',
        'Call emergency services right away and send someone to guide responders from the lobby.',
        'Never move someone with suspected head, neck, or back injury unless danger is imminent.',
      ],
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _acknowledgeGuidelines() async {
    final controller = AppScope.of(context);
    await controller.acknowledgeEmployeeGuidelines(_sections.length);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Employee safety guidelines acknowledged and logged.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final isAcknowledged = controller.hasAcknowledgedEmployeeGuidelines;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final normalized = _query.trim().toLowerCase();

    final filtered = _sections.where((section) {
      if (_selectedCategory != _GuidelineCategory.all &&
          section.category != _selectedCategory) {
        return false;
      }
      if (normalized.isEmpty) {
        return true;
      }
      if (section.title.toLowerCase().contains(normalized) ||
          section.summary.toLowerCase().contains(normalized)) {
        return true;
      }
      return section.rules.any((rule) => rule.toLowerCase().contains(normalized));
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Safety Guidelines'),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(
              top: BorderSide(color: scheme.outlineVariant.withAlpha(140)),
            ),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: SizedBox(
                width: double.infinity,
                child: isAcknowledged
                    ? FilledButton.tonalIcon(
                        key: const Key('acknowledge_guidelines_button'),
                        onPressed: _acknowledgeGuidelines,
                        icon: const Icon(Icons.verified_rounded),
                        label: const Text('Acknowledged — Re-confirm'),
                      )
                    : FilledButton.icon(
                        key: const Key('acknowledge_guidelines_button'),
                        onPressed: _acknowledgeGuidelines,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Acknowledge Safety Guidelines'),
                      ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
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
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(28),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.policy_outlined,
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
                              'Workplace Safety Handbook',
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
                              '${_sections.length} essential policy sections for everyday safety and emergency evacuation.',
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
                ),
                const SizedBox(height: 14),
                TextField(
                  key: const Key('guidelines_search_field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText:
                        'Search guidelines (e.g. handrail, visitors, cables)',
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _GuidelineCategory.values.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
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
                const SizedBox(height: 14),
                if (filtered.isEmpty)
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
                          Icon(
                            Icons.search_off_rounded,
                            size: 38,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No matching guidelines found',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          FilledButton.tonal(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _query = '';
                                _selectedCategory = _GuidelineCategory.all;
                              });
                            },
                            child: const Text('Reset filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map(
                    (section) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _GuidelineCard(section: section),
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

class _GuidelineCard extends StatelessWidget {
  const _GuidelineCard({required this.section});

  final _GuidelineSection section;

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
              Container(width: 4, color: section.accent),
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
                              color: section.accent.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              section.icon,
                              color: section.accent,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  section.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  section.summary,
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
                      ...section.rules.map(
                        (rule) => Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 16,
                                  color: section.accent,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  rule,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidelineSection {
  const _GuidelineSection({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.icon,
    required this.accent,
    required this.rules,
  });

  final String id;
  final _GuidelineCategory category;
  final String title;
  final String summary;
  final IconData icon;
  final Color accent;
  final List<String> rules;
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/response_guide.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/guide_card.dart';
import 'accessibility_support_screen.dart';
import 'employee_guidelines_screen.dart';
import 'evacuation_procedures_screen.dart';
import 'fire_safety_screen.dart';
import 'first_aid_screen.dart';
import 'guide_detail_screen.dart';

enum _GuideFilter {
  all('All'),
  critical('Critical'),
  high('High'),
  moderate('Moderate'),
  reviewed('Reviewed');

  const _GuideFilter(this.label);
  final String label;
}

class RespondScreen extends StatefulWidget {
  const RespondScreen({super.key});

  @override
  State<RespondScreen> createState() => _RespondScreenState();
}

class _RespondScreenState extends State<RespondScreen> {
  final TextEditingController _searchController = TextEditingController();
  _GuideFilter _selectedFilter = _GuideFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openGuide(ResponseGuide guide) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuideDetailScreen(guideId: guide.id),
      ),
    );
  }

  Future<void> _copyEmergencyNumber(String number) async {
    await Clipboard.setData(ClipboardData(text: number));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied emergency number: $number')),
    );
  }

  bool _matchesFilter(ResponseGuide guide) {
    switch (_selectedFilter) {
      case _GuideFilter.all:
        return true;
      case _GuideFilter.critical:
        return guide.severity == GuideSeverity.critical;
      case _GuideFilter.high:
        return guide.severity == GuideSeverity.high;
      case _GuideFilter.moderate:
        return guide.severity == GuideSeverity.moderate;
      case _GuideFilter.reviewed:
        return guide.lastReviewedAt != null;
    }
  }

  bool _matchesQuery(ResponseGuide guide) {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return true;
    }
    if (guide.title.toLowerCase().contains(normalized) ||
        guide.hazardType.toLowerCase().contains(normalized) ||
        guide.summary.toLowerCase().contains(normalized)) {
      return true;
    }
    return guide.steps.any(
      (step) =>
          step.title.toLowerCase().contains(normalized) ||
          step.instruction.toLowerCase().contains(normalized),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final guides = controller.responseGuides;
    final totalGuides = guides.length;
    final reviewedCount = controller.reviewedGuidesCount;
    final progress = totalGuides == 0 ? 0.0 : reviewedCount / totalGuides;
    final emergencyNumber = controller.profile.emergencyNumber.trim();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final filteredGuides = guides
        .where((guide) => _matchesFilter(guide) && _matchesQuery(guide))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Respond'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$reviewedCount/$totalGuides reviewed',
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _GuidesHeroBanner(
                      reviewedCount: reviewedCount,
                      totalGuides: totalGuides,
                      progress: progress,
                      onStartFireGuide: guides.isEmpty
                          ? null
                          : () => _openGuide(guides.first),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      color: AppTheme.seedPrimary.withAlpha(isDark ? 36 : 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: AppTheme.seedPrimary
                              .withAlpha(isDark ? 105 : 65),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const EvacuationProceduresScreen(),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppTheme.seedPrimary
                                      .withAlpha(isDark ? 56 : 26),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.format_list_numbered_rounded,
                                  color: isDark
                                      ? const Color(0xFF5EEAD4)
                                      : AppTheme.seedPrimary,
                                  size: 21,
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
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      'Guided walkthrough for Fire, Smoke, Earthquake & Outage.',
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
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      color: AppTheme.alertCrimson.withAlpha(isDark ? 34 : 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: AppTheme.alertCrimson
                              .withAlpha(isDark ? 95 : 55),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const FireSafetyScreen(),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppTheme.alertCrimson
                                      .withAlpha(isDark ? 56 : 26),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.local_fire_department_rounded,
                                  color: isDark
                                      ? const Color(0xFFFCA5A5)
                                      : AppTheme.alertCrimson,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Fire Safety Instructions (RACE & PASS)',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      'Extinguisher classes, door heat checks, and Do / Don\'t rules.',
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
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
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
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const EmployeeGuidelinesScreen(),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppTheme.seedPrimary
                                      .withAlpha(isDark ? 52 : 24),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.policy_outlined,
                                  color: isDark
                                      ? const Color(0xFF5EEAD4)
                                      : AppTheme.seedPrimary,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Employee Safety Guidelines',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      'Workplace policies, visitor care, and hazard reporting.',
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
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      color: AppTheme.safeGreen.withAlpha(isDark ? 34 : 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: AppTheme.safeGreen.withAlpha(isDark ? 95 : 55),
                        ),
                      ),
                      child: InkWell(
                        key: const Key('open_first_aid_card'),
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const FirstAidScreen(),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppTheme.safeGreen
                                      .withAlpha(isDark ? 56 : 26),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.medical_services_rounded,
                                  color: isDark
                                      ? const Color(0xFF86EFAC)
                                      : AppTheme.safeGreen,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'First-Aid Safety Info (DR. ABC)',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      'Bleeding, burns, choking, AED locations, and quick care steps.',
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
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      color: const Color(0xFF0284C7).withAlpha(isDark ? 36 : 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: const Color(0xFF0284C7)
                              .withAlpha(isDark ? 105 : 65),
                        ),
                      ),
                      child: InkWell(
                        key: const Key('open_accessibility_respond_card'),
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const AccessibilitySupportScreen(),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0284C7)
                                      .withAlpha(isDark ? 56 : 24),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.accessible_forward_rounded,
                                  color: Color(0xFF0284C7),
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Accessibility Support Instructions',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      'Mobility, visual, hearing, sensory & Area of Refuge guidance.',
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
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (emergencyNumber.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        color: AppTheme.alertCrimson
                            .withAlpha(isDark ? 36 : 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: AppTheme.alertCrimson
                                .withAlpha(isDark ? 95 : 55),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.phone_in_talk_rounded,
                                size: 18,
                                color: isDark
                                    ? const Color(0xFFFCA5A5)
                                    : AppTheme.alertCrimson,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Saved Emergency #: $emergencyNumber',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _copyEmergencyNumber(emergencyNumber),
                                icon: const Icon(Icons.copy_rounded, size: 15),
                                label: const Text('Copy'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('guide_search_field'),
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText:
                            'Search hazards or actions (e.g. fire, stairs, smoke)',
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
                        children: _GuideFilter.values.map((filter) {
                          final selected = _selectedFilter == filter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(filter.label),
                              selected: selected,
                              onSelected: (_) {
                                setState(() => _selectedFilter = filter);
                              },
                            ),
                          );
                        }).toList(growable: false),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (filteredGuides.isEmpty)
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        color: scheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(color: scheme.outlineVariant),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: <Widget>[
                              Icon(
                                Icons.search_off_rounded,
                                size: 40,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No matching guides found',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try clearing the search query or selecting a different severity filter.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 14),
                              FilledButton.tonal(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _query = '';
                                    _selectedFilter = _GuideFilter.all;
                                  });
                                },
                                child: const Text('Reset filters'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (isWide)
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: filteredGuides.map((guide) {
                          return SizedBox(
                            width: (mathMinWidth(constraints.maxWidth) - 14) / 2,
                            child: GuideCard(
                              guide: guide,
                              onTap: () => _openGuide(guide),
                            ),
                          );
                        }).toList(growable: false),
                      )
                    else
                      Column(
                        children: filteredGuides.map((guide) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GuideCard(
                              guide: guide,
                              onTap: () => _openGuide(guide),
                            ),
                          );
                        }).toList(growable: false),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  double mathMinWidth(double availableWidth) {
    const horizontalPadding = 32.0;
    final usable = availableWidth - horizontalPadding;
    return usable > 1120 ? 1120 : usable;
  }
}

class _GuidesHeroBanner extends StatelessWidget {
  const _GuidesHeroBanner({
    required this.reviewedCount,
    required this.totalGuides,
    required this.progress,
    this.onStartFireGuide,
  });

  final int reviewedCount;
  final int totalGuides;
  final double progress;
  final VoidCallback? onStartFireGuide;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const <Color>[
                  Color(0xFF0F2D33),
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
            ? Border.all(color: const Color(0xFF2DD4BF).withAlpha(55))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(28),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Emergency Response Guides',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Offline action steps, Do / Don\'t rules, and evacuation priorities.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withAlpha(218),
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
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF5EEAD4)),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '$reviewedCount of $totalGuides guides reviewed · Never use elevators',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white.withAlpha(225),
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (onStartFireGuide != null)
                Material(
                  color: Colors.white.withAlpha(32),
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onStartFireGuide,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 14,
                            color: Color(0xFFFCD34D),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Open Fire Guide',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

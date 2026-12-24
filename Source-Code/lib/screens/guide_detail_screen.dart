import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/office_profile.dart';
import '../models/response_guide.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/guide_card.dart';
import 'exit_routes_screen.dart';

enum _DetailTab {
  steps('Steps'),
  doRules('Do'),
  dontRules("Don't");

  const _DetailTab(this.label);
  final String label;
}

class GuideDetailScreen extends StatefulWidget {
  const GuideDetailScreen({super.key, required this.guideId});

  final String guideId;

  @override
  State<GuideDetailScreen> createState() => _GuideDetailScreenState();
}

class _GuideDetailScreenState extends State<GuideDetailScreen> {
  _DetailTab _selectedTab = _DetailTab.steps;

  Future<void> _markReviewed(ResponseGuide guide) async {
    final controller = AppScope.of(context);
    await controller.markGuideReviewed(guide.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Marked "${guide.title}" as reviewed and logged.'),
      ),
    );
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
    final guide = controller.guideById(widget.guideId);
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    if (guide == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Evacuation Guide')),
        body: Center(
          child: Text('Guide "${widget.guideId}" was not found.'),
        ),
      );
    }

    final accent = GuideVisuals.accentFor(guide.severity);
    final badgeFg = GuideVisuals.badgeTextColor(guide.severity, isDark: isDark);
    final icon = GuideVisuals.iconFor(guide.hazardType);
    final isReviewed = guide.lastReviewedAt != null;
    final profile = controller.profile;

    return Scaffold(
      appBar: AppBar(
        title: Text(guide.hazardType),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: accent.withAlpha(isDark ? 42 : 18),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: accent.withAlpha(isDark ? 95 : 55),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accent.withAlpha(isDark ? 64 : 28),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(icon, color: badgeFg, size: 26),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withAlpha(isDark ? 64 : 28),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${guide.severity.label} Priority',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: badgeFg,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                if (isReviewed)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.safeGreen
                                          .withAlpha(isDark ? 52 : 24),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Reviewed ${GuideVisuals.formatShortDate(guide.lastReviewedAt!)}',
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
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        guide.title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        guide.summary,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.45,
                            ),
                      ),
                    ],
                  ),
                ),
                if (profile.hasExitDetails ||
                    profile.emergencyNumber.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  _SavedPlanReferenceCard(
                    profile: profile,
                    onCopyEmergency: profile.emergencyNumber.trim().isEmpty
                        ? null
                        : () => _copyNumber(profile.emergencyNumber.trim()),
                    onOpenMap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ExitRoutesScreen(),
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_DetailTab>(
                    segments: const <ButtonSegment<_DetailTab>>[
                      ButtonSegment<_DetailTab>(
                        value: _DetailTab.steps,
                        label: Text('Steps'),
                        icon: Icon(Icons.format_list_numbered_rounded),
                      ),
                      ButtonSegment<_DetailTab>(
                        value: _DetailTab.doRules,
                        label: Text('Do'),
                        icon: Icon(Icons.check_circle_outline_rounded),
                      ),
                      ButtonSegment<_DetailTab>(
                        value: _DetailTab.dontRules,
                        label: Text("Don't"),
                        icon: Icon(Icons.block_rounded),
                      ),
                    ],
                    selected: <_DetailTab>{_selectedTab},
                    onSelectionChanged: (selection) {
                      setState(() => _selectedTab = selection.first);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                if (_selectedTab == _DetailTab.steps)
                  _StepsTimelineList(steps: guide.steps)
                else if (_selectedTab == _DetailTab.doRules)
                  _RuleListCard(
                    items: guide.doList,
                    isPositive: true,
                    heading: 'Recommended Actions',
                  )
                else
                  _RuleListCard(
                    items: guide.dontList,
                    isPositive: false,
                    heading: 'Mistakes to Avoid',
                  ),
              ],
            ),
          ),
        ),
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
              constraints: const BoxConstraints(maxWidth: 820),
              child: SizedBox(
                width: double.infinity,
                child: isReviewed
                    ? FilledButton.tonalIcon(
                        key: const Key('mark_guide_reviewed_button'),
                        onPressed: () => _markReviewed(guide),
                        icon: const Icon(Icons.verified_rounded),
                        label: const Text('Reviewed — Log Again'),
                      )
                    : FilledButton.icon(
                        key: const Key('mark_guide_reviewed_button'),
                        onPressed: () => _markReviewed(guide),
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Mark as Reviewed'),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedPlanReferenceCard extends StatelessWidget {
  const _SavedPlanReferenceCard({
    required this.profile,
    this.onCopyEmergency,
    required this.onOpenMap,
  });

  final OfficeProfile profile;
  final VoidCallback? onCopyEmergency;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final floor = profile.floor.trim();
    final primary = profile.primaryExit.trim();
    final alternate = profile.alternateExit.trim();
    final assembly = profile.assemblyPoint.trim();
    final emergency = profile.emergencyNumber.trim();

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppTheme.seedPrimary.withAlpha(isDark ? 105 : 70),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: isDark
                      ? const Color(0xFF5EEAD4)
                      : AppTheme.seedPrimary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    floor.isEmpty
                        ? 'Your Saved Exit Plan'
                        : 'Your Saved Plan (Floor: $floor)',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                if (emergency.isNotEmpty && onCopyEmergency != null)
                  TextButton.icon(
                    onPressed: onCopyEmergency,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 14),
                    label: Text(emergency),
                  ),
                TextButton.icon(
                  onPressed: onOpenMap,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: const Icon(Icons.map_outlined, size: 15),
                  label: const Text('Map'),
                ),
              ],
            ),
            if (primary.isNotEmpty ||
                alternate.isNotEmpty ||
                assembly.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  if (primary.isNotEmpty)
                    _PlanChip(label: 'Primary: $primary'),
                  if (alternate.isNotEmpty)
                    _PlanChip(label: 'Alternate: $alternate'),
                  if (assembly.isNotEmpty)
                    _PlanChip(label: 'Assembly: $assembly'),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlanChip extends StatelessWidget {
  const _PlanChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _StepsTimelineList extends StatelessWidget {
  const _StepsTimelineList({required this.steps});

  final List<ResponseStep> steps;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Column(
      children: List<Widget>.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        final accent =
            step.isCritical ? AppTheme.alertCrimson : AppTheme.seedPrimary;
        final badgeFg = step.isCritical
            ? (isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson)
            : (isDark ? const Color(0xFF5EEAD4) : AppTheme.seedPrimary);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: 40,
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: accent.withAlpha(isDark ? 52 : 26),
                        shape: BoxShape.circle,
                        border: Border.all(color: accent, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          '${step.order}',
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: badgeFg,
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
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                  child: Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    color: scheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: step.isCritical
                            ? AppTheme.alertCrimson
                                .withAlpha(isDark ? 95 : 65)
                            : scheme.outlineVariant
                                .withAlpha(isDark ? 120 : 180),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  step.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              if (step.isCritical) ...<Widget>[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.alertCrimson
                                        .withAlpha(isDark ? 48 : 22),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'CRITICAL',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: badgeFg,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.4,
                                        ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            step.instruction,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.45,
                                ),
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
      }),
    );
  }
}

class _RuleListCard extends StatelessWidget {
  const _RuleListCard({
    required this.items,
    required this.isPositive,
    required this.heading,
  });

  final List<String> items;
  final bool isPositive;
  final String heading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = isPositive ? AppTheme.safeGreen : AppTheme.alertCrimson;
    final fg = isPositive
        ? (isDark ? const Color(0xFF86EFAC) : AppTheme.safeGreen)
        : (isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson);
    final icon =
        isPositive ? Icons.check_circle_rounded : Icons.cancel_rounded;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: accent.withAlpha(isDark ? 95 : 55)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: fg, size: 20),
                const SizedBox(width: 8),
                Text(
                  heading,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.asMap().entries.map((entry) {
              final isLast = entry.key == items.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accent.withAlpha(isDark ? 28 : 14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(icon, size: 18, color: fg),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(height: 1.4),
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
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'exit_routes_screen.dart';

enum _AssemblyFilter {
  all('All Zones'),
  accessible('Accessible'),
  covered('Covered');

  const _AssemblyFilter(this.label);
  final String label;
}

class AssemblyPointsScreen extends StatefulWidget {
  const AssemblyPointsScreen({super.key});

  @override
  State<AssemblyPointsScreen> createState() => _AssemblyPointsScreenState();
}

class _AssemblyPointsScreenState extends State<AssemblyPointsScreen> {
  static const List<_AssemblyPointData> _points = <_AssemblyPointData>[
    _AssemblyPointData(
      id: 'zone-a',
      code: 'A',
      name: 'North Courtyard Flagpole',
      role: 'Primary Muster',
      distanceLabel: '~65 m · ~1 min',
      capacityLabel: '250 people',
      bestFrom: 'Stairwell A (North-West)',
      notes:
          'Open paved courtyard directly north of the main entrance. Gather in floor groups by the posted warden sign.',
      accent: AppTheme.safeGreen,
      isAccessible: true,
      isCovered: false,
    ),
    _AssemblyPointData(
      id: 'zone-b',
      code: 'B',
      name: 'East Lawn Plaza',
      role: 'Alternate Muster',
      distanceLabel: '~95 m · ~2 min',
      capacityLabel: '300 people',
      bestFrom: 'Stairwell B (North-East)',
      notes:
          'Use when Stairwell A or the North Courtyard is obstructed, smoky, or assigned to emergency vehicles.',
      accent: AppTheme.warningAmber,
      isAccessible: true,
      isCovered: false,
    ),
    _AssemblyPointData(
      id: 'zone-c',
      code: 'C',
      name: 'South Covered Pavilion',
      role: 'Weather & Support',
      distanceLabel: '~110 m · ~2 min',
      capacityLabel: '180 people',
      bestFrom: 'South Service Exit',
      notes:
          'Step-free sheltered canopy reserved for rain, extreme heat, and evacuees needing seating or mobility support.',
      accent: Color(0xFF0284C7),
      isAccessible: true,
      isCovered: true,
    ),
    _AssemblyPointData(
      id: 'zone-d',
      code: 'D',
      name: 'West Visitor Lot (Row 4)',
      role: 'Overflow Zone',
      distanceLabel: '~140 m · ~3 min',
      capacityLabel: '220 people',
      bestFrom: 'West Perimeter Path',
      notes:
          'Clear open-air overflow area well away from glass facades and emergency vehicle fire lanes.',
      accent: Color(0xFF7C3AED),
      isAccessible: false,
      isCovered: false,
    ),
  ];

  String _selectedId = 'zone-a';
  _AssemblyFilter _filter = _AssemblyFilter.all;

  Future<void> _setAsMyAssemblyPoint(_AssemblyPointData point) async {
    final controller = AppScope.of(context);
    final updated = controller.profile.copyWith(
      assemblyPoint: 'Zone ${point.code} — ${point.name}',
    );
    await controller.updateProfile(updated);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved "${updated.assemblyPoint}" as your assembly point.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final savedAssembly = controller.profile.assemblyPoint.trim();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final filtered = _points.where((point) {
      switch (_filter) {
        case _AssemblyFilter.all:
          return true;
        case _AssemblyFilter.accessible:
          return point.isAccessible;
        case _AssemblyFilter.covered:
          return point.isCovered;
      }
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assembly Point Locations'),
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
            label: const Text('Routes'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(18),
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
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(30),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.groups_rounded,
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
                              savedAssembly.isEmpty
                                  ? 'Choose Your Assembly Point'
                                  : 'Your Assembly Point',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: Colors.white.withAlpha(224),
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              savedAssembly.isEmpty
                                  ? 'Tap a zone below to save it offline'
                                  : savedAssembly,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: scheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: BorderSide(
                      color:
                          scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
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
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Campus Muster Zone Map',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              'Pinch to zoom',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            color: isDark
                                ? const Color(0xFF0A1D18)
                                : const Color(0xFFECFDF5),
                            child: AspectRatio(
                              aspectRatio: 16 / 10,
                              child: InteractiveViewer(
                                minScale: 1,
                                maxScale: 3,
                                child: CustomPaint(
                                  painter: _CampusMusterPainter(
                                    selectedId: _selectedId,
                                    isDark: isDark,
                                  ),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: const <Widget>[
                            _MusterLegend(
                              color: AppTheme.safeGreen,
                              label: 'Zone A (Primary)',
                            ),
                            _MusterLegend(
                              color: AppTheme.warningAmber,
                              label: 'Zone B (Alt)',
                            ),
                            _MusterLegend(
                              color: Color(0xFF0284C7),
                              label: 'Zone C (Covered)',
                            ),
                            _MusterLegend(
                              color: Color(0xFF7C3AED),
                              label: 'Zone D (Overflow)',
                            ),
                            _MusterLegend(
                              color: AppTheme.alertCrimson,
                              label: 'Fire Lane',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const SectionHeader(title: 'Designated Gathering Zones'),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _AssemblyFilter.values.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          key: Key('assembly_filter_${filter.name}'),
                          label: Text(filter.label),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
                const SizedBox(height: 12),
                ...filtered.map((point) {
                  final isSelected = _selectedId == point.id;
                  final expectedName = 'Zone ${point.code} — ${point.name}';
                  final isSaved = savedAssembly == expectedName;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _AssemblyPointCard(
                      point: point,
                      isSelected: isSelected,
                      isSaved: isSaved,
                      onSelect: () => setState(() => _selectedId = point.id),
                      onSetDefault: () => _setAsMyAssemblyPoint(point),
                    ),
                  );
                }),
                const SizedBox(height: 4),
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
                          'Stay inside your assigned zone for floor-warden headcount and keep fire lanes unobstructed until emergency responders declare All-Clear.',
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

class _MusterLegend extends StatelessWidget {
  const _MusterLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _AssemblyPointCard extends StatelessWidget {
  const _AssemblyPointCard({
    required this.point,
    required this.isSelected,
    required this.isSaved,
    required this.onSelect,
    required this.onSetDefault,
  });

  final _AssemblyPointData point;
  final bool isSelected;
  final bool isSaved;
  final VoidCallback onSelect;
  final VoidCallback onSetDefault;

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
          width: isSelected ? 1.8 : 1,
          color: isSelected
              ? point.accent
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onSelect,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(width: 4, color: point.accent),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: point.accent.withAlpha(isDark ? 52 : 24),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Center(
                                child: Text(
                                  point.code,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: point.accent,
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
                                    'Zone ${point.code} · ${point.name}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${point.role} · Best from ${point.bestFrom}',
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
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            _InfoPill(
                              icon: Icons.directions_walk_rounded,
                              label: point.distanceLabel,
                            ),
                            _InfoPill(
                              icon: Icons.groups_outlined,
                              label: point.capacityLabel,
                            ),
                            if (point.isAccessible)
                              const _InfoPill(
                                icon: Icons.accessible_forward_rounded,
                                label: 'Accessible',
                              ),
                            if (point.isCovered)
                              const _InfoPill(
                                icon: Icons.umbrella_outlined,
                                label: 'Covered',
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          point.notes,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: isSaved
                              ? FilledButton.tonalIcon(
                                  onPressed: null,
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 36),
                                  ),
                                  icon: const Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('My Assembly Point'),
                                )
                              : FilledButton.tonalIcon(
                                  key: Key('set_assembly_${point.id}'),
                                  onPressed: onSetDefault,
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 36),
                                  ),
                                  icon: const Icon(
                                    Icons.bookmark_add_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Set as My Assembly Point'),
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
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _AssemblyPointData {
  const _AssemblyPointData({
    required this.id,
    required this.code,
    required this.name,
    required this.role,
    required this.distanceLabel,
    required this.capacityLabel,
    required this.bestFrom,
    required this.notes,
    required this.accent,
    required this.isAccessible,
    required this.isCovered,
  });

  final String id;
  final String code;
  final String name;
  final String role;
  final String distanceLabel;
  final String capacityLabel;
  final String bestFrom;
  final String notes;
  final Color accent;
  final bool isAccessible;
  final bool isCovered;
}

class _CampusMusterPainter extends CustomPainter {
  const _CampusMusterPainter({
    required this.selectedId,
    required this.isDark,
  });

  static const double _designWidth = 640;
  static const double _designHeight = 400;

  final String selectedId;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / _designWidth,
      size.height / _designHeight,
    );
    final offsetX = (size.width - _designWidth * scale) / 2;
    final offsetY = (size.height - _designHeight * scale) / 2;

    canvas.save();
    canvas.translate(offsetX, offsetY);
    canvas.scale(scale, scale);

    final bgFill = isDark ? const Color(0xFF0A1D18) : const Color(0xFFECFDF5);
    final roadFill = isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final bldgFill = isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
    final bldgStroke = isDark ? const Color(0xFF64748B) : const Color(0xFF475569);
    final textColor = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF0F172A);

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _designWidth, _designHeight),
      Paint()..color = bgFill,
    );

    // Fire Lane Perimeter Road (Right + Top edge segment)
    canvas.drawRect(
      const Rect.fromLTWH(452, 0, 42, _designHeight),
      Paint()..color = roadFill,
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 108, _designWidth, 26),
      Paint()..color = roadFill,
    );
    _drawLabel(
      canvas,
      const Offset(473, 210),
      'FIRE\nLANE',
      color: isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson,
      fontSize: 9.5,
    );

    // Office Building center
    final bldgRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(200, 152, 224, 128),
      const Radius.circular(10),
    );
    canvas.drawRRect(bldgRect, Paint()..color = bldgFill);
    canvas.drawRRect(
      bldgRect,
      Paint()
        ..color = bldgStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    _drawLabel(
      canvas,
      const Offset(312, 216),
      'MAIN OFFICE\nBUILDING',
      color: textColor,
      fontSize: 12,
    );

    // Walking lines from building to zones
    _drawDashed(
      canvas,
      const Offset(260, 152),
      const Offset(260, 88),
      AppTheme.safeGreen.withAlpha(selectedId == 'zone-a' ? 255 : 100),
    );
    _drawDashed(
      canvas,
      const Offset(424, 198),
      const Offset(522, 198),
      AppTheme.warningAmber.withAlpha(selectedId == 'zone-b' ? 255 : 100),
    );
    _drawDashed(
      canvas,
      const Offset(312, 280),
      const Offset(312, 322),
      const Color(0xFF0284C7).withAlpha(selectedId == 'zone-c' ? 255 : 100),
    );
    _drawDashed(
      canvas,
      const Offset(200, 216),
      const Offset(146, 216),
      const Color(0xFF7C3AED).withAlpha(selectedId == 'zone-d' ? 255 : 100),
    );

    // Muster Zones
    _drawZone(
      canvas,
      const Rect.fromLTWH(172, 22, 200, 68),
      code: 'A',
      title: 'NORTH COURTYARD',
      accent: AppTheme.safeGreen,
      isSelected: selectedId == 'zone-a',
      textColor: textColor,
    );
    _drawZone(
      canvas,
      const Rect.fromLTWH(510, 152, 114, 108),
      code: 'B',
      title: 'EAST\nPLAZA',
      accent: AppTheme.warningAmber,
      isSelected: selectedId == 'zone-b',
      textColor: textColor,
    );
    _drawZone(
      canvas,
      const Rect.fromLTWH(200, 316, 224, 62),
      code: 'C',
      title: 'SOUTH PAVILION (COVERED)',
      accent: const Color(0xFF0284C7),
      isSelected: selectedId == 'zone-c',
      textColor: textColor,
    );
    _drawZone(
      canvas,
      const Rect.fromLTWH(22, 160, 128, 112),
      code: 'D',
      title: 'WEST LOT\n(OVERFLOW)',
      accent: const Color(0xFF7C3AED),
      isSelected: selectedId == 'zone-d',
      textColor: textColor,
    );

    // North Compass
    _drawLabel(
      canvas,
      const Offset(594, 28),
      'N ↑',
      color: textColor,
      fontSize: 12,
    );

    canvas.restore();
  }

  void _drawZone(
    Canvas canvas,
    Rect rect, {
    required String code,
    required String title,
    required Color accent,
    required bool isSelected,
    required Color textColor,
  }) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));
    canvas.drawRRect(
      rrect,
      Paint()..color = accent.withAlpha(isSelected ? 78 : 34),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 3.2 : 1.8,
    );
    _drawLabel(
      canvas,
      Offset(rect.center.dx, rect.center.dy - 10),
      'ZONE $code',
      color: accent,
      fontSize: 12,
    );
    _drawLabel(
      canvas,
      Offset(rect.center.dx, rect.center.dy + 10),
      title,
      color: textColor,
      fontSize: 9.2,
    );
  }

  void _drawDashed(Canvas canvas, Offset start, Offset end, Color color) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist == 0) {
      return;
    }
    final ux = dx / dist;
    final uy = dy / dist;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    var pos = 0.0;
    while (pos < dist) {
      final next = math.min(pos + 7, dist);
      canvas.drawLine(
        Offset(start.dx + ux * pos, start.dy + uy * pos),
        Offset(start.dx + ux * next, start.dy + uy * next),
        paint,
      );
      pos += 12;
    }
  }

  void _drawLabel(
    Canvas canvas,
    Offset center,
    String text, {
    required Color color,
    double fontSize = 11,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CampusMusterPainter oldDelegate) {
    return oldDelegate.selectedId != selectedId || oldDelegate.isDark != isDark;
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'settings_screen.dart';

enum _MapFloor {
  ground('Ground'),
  floor2('Floor 2'),
  floor3('Floor 3'),
  floor4('Floor 4');

  const _MapFloor(this.label);
  final String label;
}

class SafeExitMapScreen extends StatefulWidget {
  const SafeExitMapScreen({super.key});

  @override
  State<SafeExitMapScreen> createState() => _SafeExitMapScreenState();
}

class _SafeExitMapScreenState extends State<SafeExitMapScreen> {
  _MapFloor _selectedFloor = _MapFloor.floor4;
  bool _showRoutes = true;
  bool _showGear = true;
  bool _showHazards = true;
  String _selectedPointId = 'stair-a';

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  List<_MapPointInfo> _pointsForFloor(
    _MapFloor floor, {
    required String primaryExit,
    required String alternateExit,
    required String assemblyPoint,
  }) {
    if (floor == _MapFloor.ground) {
      return <_MapPointInfo>[
        _MapPointInfo(
          id: 'muster',
          label: 'Assembly Point',
          detail:
              'Gather at $assemblyPoint well outside the building and clear of fire lanes. Check in with your floor warden.',
          distance: 'Safe Zone',
          accent: AppTheme.safeGreen,
          icon: Icons.groups_rounded,
        ),
        _MapPointInfo(
          id: 'main-exit',
          label: 'North Exit Doors',
          detail:
              'Direct discharge from $primaryExit straight out toward the open courtyard muster sign.',
          distance: '~12 m to muster',
          accent: AppTheme.seedPrimary,
          icon: Icons.door_front_door_outlined,
        ),
        _MapPointInfo(
          id: 'east-exit',
          label: 'East Discharge',
          detail:
              'Secondary exit from $alternateExit leading around the perimeter walkway away from utility rooms.',
          distance: '~24 m to muster',
          accent: AppTheme.warningAmber,
          icon: Icons.alt_route_rounded,
        ),
        _MapPointInfo(
          id: 'fire-lane',
          label: 'Fire Lane',
          detail:
              'Keep this roadway unobstructed for fire engines, ambulances, and incident command staging.',
          distance: 'Keep Clear',
          accent: AppTheme.alertCrimson,
          icon: Icons.local_shipping_outlined,
        ),
      ];
    }

    return <_MapPointInfo>[
      _MapPointInfo(
        id: 'stair-a',
        label: primaryExit,
        detail:
            'Primary enclosed fire-rated stairwell on the north-west corner leading straight down to Ground Level.',
        distance: '~38 m · ~45 sec',
        accent: AppTheme.safeGreen,
        icon: Icons.stairs_rounded,
      ),
      _MapPointInfo(
        id: 'stair-b',
        label: alternateExit,
        detail:
            'Alternate stairwell on the north-east side. Use if smoke or obstruction blocks the west corridor.',
        distance: '~52 m · ~60 sec',
        accent: AppTheme.warningAmber,
        icon: Icons.alt_route_rounded,
      ),
      _MapPointInfo(
        id: 'refuge',
        label: 'Area of Refuge',
        detail:
            'Protected step-free landing next to Stairwell A equipped with an emergency intercom for assisted evacuation.',
        distance: '~26 m · Step-free',
        accent: const Color(0xFF0284C7),
        icon: Icons.accessible_forward_rounded,
      ),
      _MapPointInfo(
        id: 'aed',
        label: 'AED / First Aid',
        detail:
            'Wall-mounted first-aid station and Automated External Defibrillator beside the north corridor entrance.',
        distance: '~20 m',
        accent: Color(0xFF7C3AED),
        icon: Icons.medical_services_outlined,
      ),
      _MapPointInfo(
        id: 'pull',
        label: 'Alarm Pull Station',
        detail:
            'Red manual fire alarm pull box positioned beside the stairwell entry doors. Pull firmly if you detect fire.',
        distance: '~34 m',
        accent: AppTheme.alertCrimson,
        icon: Icons.notifications_active_outlined,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final profile = controller.profile;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final primaryExit = profile.primaryExit.trim().isEmpty
        ? 'Stairwell A'
        : profile.primaryExit.trim();
    final alternateExit = profile.alternateExit.trim().isEmpty
        ? 'Stairwell B'
        : profile.alternateExit.trim();
    final assemblyPoint = profile.assemblyPoint.trim().isEmpty
        ? 'North Courtyard'
        : profile.assemblyPoint.trim();

    final points = _pointsForFloor(
      _selectedFloor,
      primaryExit: primaryExit,
      alternateExit: alternateExit,
      assemblyPoint: assemblyPoint,
    );
    final selectedPoint = points.firstWhere(
      (item) => item.id == _selectedPointId,
      orElse: () => points.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safe Exit Map'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit office exit details',
            onPressed: _openSettings,
            icon: const Icon(Icons.edit_location_alt_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _MapFloor.values.map((floor) {
                      final selected = _selectedFloor == floor;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: Key('map_floor_${floor.name}'),
                          label: Text(floor.label),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _selectedFloor = floor;
                              _selectedPointId =
                                  floor == _MapFloor.ground ? 'muster' : 'stair-a';
                            });
                          },
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
                const SizedBox(height: 12),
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
                              Icons.explore_outlined,
                              size: 19,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedFloor == _MapFloor.ground
                                    ? 'Ground Level & Assembly Point Map'
                                    : '${_selectedFloor.label} Safe Exit Map',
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
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'N ↑',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            FilterChip(
                              key: const Key('layer_routes_chip'),
                              label: const Text('Exit Routes'),
                              selected: _showRoutes,
                              onSelected: (value) {
                                setState(() => _showRoutes = value);
                              },
                            ),
                            FilterChip(
                              key: const Key('layer_gear_chip'),
                              label: const Text('Safety Gear'),
                              selected: _showGear,
                              onSelected: (value) {
                                setState(() => _showGear = value);
                              },
                            ),
                            FilterChip(
                              key: const Key('layer_hazards_chip'),
                              label: const Text('Hazards'),
                              selected: _showHazards,
                              onSelected: (value) {
                                setState(() => _showHazards = value);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            color: isDark
                                ? const Color(0xFF0B1220)
                                : const Color(0xFFF1F5F9),
                            child: AspectRatio(
                              aspectRatio: 16 / 10,
                              child: InteractiveViewer(
                                minScale: 1,
                                maxScale: 3.5,
                                child: CustomPaint(
                                  painter: _SafeExitMapPainter(
                                    isGroundFloor:
                                        _selectedFloor == _MapFloor.ground,
                                    floorLabel: _selectedFloor.label,
                                    assemblyName: assemblyPoint,
                                    showRoutes: _showRoutes,
                                    showGear: _showGear,
                                    showHazards: _showHazards,
                                    isDark: isDark,
                                  ),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: const <Widget>[
                            _MapLegend(
                              color: AppTheme.safeGreen,
                              label: 'Safe Exit / Muster',
                            ),
                            _MapLegend(
                              color: AppTheme.warningAmber,
                              label: 'Alternate / Ext.',
                            ),
                            _MapLegend(
                              color: Color(0xFF0284C7),
                              label: 'Area of Refuge',
                            ),
                            _MapLegend(
                              color: Color(0xFF7C3AED),
                              label: 'AED / First Aid',
                            ),
                            _MapLegend(
                              color: AppTheme.alertCrimson,
                              label: 'Hazard / Pull Box',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Key Safety Locations',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: points.map((point) {
                      final selected = point.id == selectedPoint.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: Key('map_point_${point.id}'),
                          avatar: Icon(
                            point.icon,
                            size: 16,
                            color: selected ? Colors.white : point.accent,
                          ),
                          label: Text(point.label),
                          selected: selected,
                          selectedColor: point.accent,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : null,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() => _selectedPointId = point.id);
                          },
                        ),
                      );
                    }).toList(growable: false),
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
                      color: selectedPoint.accent.withAlpha(isDark ? 110 : 75),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color:
                                selectedPoint.accent.withAlpha(isDark ? 52 : 24),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            selectedPoint.icon,
                            color: selectedPoint.accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      selectedPoint.label,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selectedPoint.accent
                                          .withAlpha(isDark ? 48 : 22),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      selectedPoint.distance,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: selectedPoint.accent,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                selectedPoint.detail,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                              ),
                            ],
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
                          'Representative offline safe exit map. Always obey illuminated EXIT signs and posted building floor placards.',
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

class _MapLegend extends StatelessWidget {
  const _MapLegend({required this.color, required this.label});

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

class _MapPointInfo {
  const _MapPointInfo({
    required this.id,
    required this.label,
    required this.detail,
    required this.distance,
    required this.accent,
    required this.icon,
  });

  final String id;
  final String label;
  final String detail;
  final String distance;
  final Color accent;
  final IconData icon;
}

class _SafeExitMapPainter extends CustomPainter {
  const _SafeExitMapPainter({
    required this.isGroundFloor,
    required this.floorLabel,
    required this.assemblyName,
    required this.showRoutes,
    required this.showGear,
    required this.showHazards,
    required this.isDark,
  });

  static const double _designWidth = 640;
  static const double _designHeight = 400;

  final bool isGroundFloor;
  final String floorLabel;
  final String assemblyName;
  final bool showRoutes;
  final bool showGear;
  final bool showHazards;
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

    if (isGroundFloor) {
      _paintGroundFloor(canvas);
    } else {
      _paintUpperFloor(canvas);
    }

    canvas.restore();
  }

  void _paintGroundFloor(Canvas canvas) {
    final yardFill =
        isDark ? const Color(0xFF0A241A) : const Color(0xFFECFDF5);
    final roadFill =
        isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0);
    final bldgFill =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
    final wallColor =
        isDark ? const Color(0xFF64748B) : const Color(0xFF64748B);
    final textColor =
        isDark ? const Color(0xFFE2E8F0) : const Color(0xFF0F172A);

    // Outdoor courtyard
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _designWidth, _designHeight),
      Paint()..color = yardFill,
    );

    // Fire Lane roadway (bottom-to-top right strip)
    if (showHazards) {
      canvas.drawRect(
        const Rect.fromLTWH(514, 0, 126, _designHeight),
        Paint()..color = roadFill,
      );
      _drawLabel(
        canvas,
        const Offset(577, 198),
        'FIRE LANE\nKEEP CLEAR',
        color: isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson,
        fontSize: 11,
      );
    }

    // Assembly point safe zone (top-left courtyard)
    final musterRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(34, 24, 250, 96),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      musterRect,
      Paint()..color = AppTheme.safeGreen.withAlpha(isDark ? 80 : 42),
    );
    canvas.drawRRect(
      musterRect,
      Paint()
        ..color = AppTheme.safeGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawLabel(
      canvas,
      const Offset(159, 64),
      'ASSEMBLY POINT',
      color: isDark ? const Color(0xFF86EFAC) : AppTheme.safeGreen,
      fontSize: 13,
    );
    _drawLabel(
      canvas,
      const Offset(159, 86),
      assemblyName.toUpperCase(),
      color: textColor,
      fontSize: 10,
    );

    // Building footprint
    final bldgRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(44, 174, 424, 186),
      const Radius.circular(10),
    );
    canvas.drawRRect(bldgRect, Paint()..color = bldgFill);
    canvas.drawRRect(
      bldgRect,
      Paint()
        ..color = wallColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    _drawLabel(
      canvas,
      const Offset(256, 266),
      'MAIN OFFICE BUILDING (GROUND)',
      color: textColor.withAlpha(190),
      fontSize: 12,
    );

    // North & East exits
    canvas.drawRect(
      const Rect.fromLTWH(92, 162, 64, 22),
      Paint()..color = AppTheme.safeGreen,
    );
    _drawLabel(
      canvas,
      const Offset(124, 173),
      'EXIT A',
      color: Colors.white,
      fontSize: 9.5,
    );

    canvas.drawRect(
      const Rect.fromLTWH(364, 162, 64, 22),
      Paint()..color = AppTheme.warningAmber,
    );
    _drawLabel(
      canvas,
      const Offset(396, 173),
      'EXIT B',
      color: Colors.white,
      fontSize: 9.5,
    );

    if (showRoutes) {
      _drawArrowLine(
        canvas,
        const <Offset>[Offset(124, 162), Offset(124, 124)],
        color: AppTheme.safeGreen,
        strokeWidth: 4.5,
      );
      _drawArrowLine(
        canvas,
        const <Offset>[
          Offset(396, 162),
          Offset(396, 72),
          Offset(290, 72),
        ],
        color: AppTheme.warningAmber,
        strokeWidth: 4.0,
      );
    }
  }

  void _paintUpperFloor(Canvas canvas) {
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final corridorColor =
        isDark ? const Color(0xFF162133) : const Color(0xFFFFFFFF);
    final roomFill =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final wallColor =
        isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8);
    final textColor =
        isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B);

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _designWidth, _designHeight),
      Paint()..color = bgColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 28, 584, 344),
        const Radius.circular(8),
      ),
      Paint()..color = corridorColor,
    );

    void drawRoom(Rect rect, Color fill, Color border, String label, Color fg) {
      canvas.drawRect(rect, Paint()..color = fill);
      canvas.drawRect(
        rect,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawLabel(canvas, rect.center, label, color: fg, fontSize: 10.5);
    }

    drawRoom(
      const Rect.fromLTWH(28, 28, 120, 76),
      AppTheme.safeGreen.withAlpha(isDark ? 65 : 36),
      AppTheme.safeGreen,
      'EXIT A\nPrimary Stairs',
      isDark ? const Color(0xFF86EFAC) : AppTheme.safeGreen,
    );
    drawRoom(
      const Rect.fromLTWH(148, 28, 104, 76),
      const Color(0xFF0284C7).withAlpha(isDark ? 65 : 32),
      const Color(0xFF0284C7),
      'REFUGE\nAccessible',
      isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1),
    );
    drawRoom(
      const Rect.fromLTWH(252, 28, 136, 76),
      showHazards
          ? AppTheme.alertCrimson.withAlpha(isDark ? 65 : 28)
          : roomFill,
      showHazards ? AppTheme.alertCrimson : wallColor,
      showHazards ? 'ELEVATORS\nDO NOT USE' : 'ELEVATORS',
      showHazards
          ? (isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson)
          : textColor,
    );
    drawRoom(
      const Rect.fromLTWH(388, 28, 104, 76),
      roomFill,
      wallColor,
      'LOBBY',
      textColor,
    );
    drawRoom(
      const Rect.fromLTWH(492, 28, 120, 76),
      AppTheme.warningAmber.withAlpha(isDark ? 65 : 36),
      AppTheme.warningAmber,
      'EXIT B\nAlt. Stairs',
      isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
    );

    drawRoom(
      const Rect.fromLTWH(28, 166, 136, 102),
      showHazards
          ? AppTheme.alertCrimson.withAlpha(isDark ? 36 : 16)
          : roomFill,
      wallColor,
      showHazards ? 'ELECTRICAL\n& UTILITY' : 'UTILITY',
      textColor,
    );
    drawRoom(
      const Rect.fromLTWH(228, 166, 168, 102),
      roomFill,
      wallColor,
      'CONFERENCE\n($floorLabel)',
      textColor,
    );
    drawRoom(
      const Rect.fromLTWH(456, 166, 156, 102),
      roomFill,
      wallColor,
      'PANTRY\nBreak Area',
      textColor,
    );
    drawRoom(
      const Rect.fromLTWH(28, 304, 584, 68),
      roomFill.withAlpha(isDark ? 190 : 160),
      wallColor,
      'OPEN OFFICE WORKSTATIONS',
      textColor.withAlpha(185),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 28, 584, 344),
        const Radius.circular(8),
      ),
      Paint()
        ..color = wallColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    if (showRoutes) {
      _drawArrowLine(
        canvas,
        const <Offset>[
          Offset(196, 336),
          Offset(196, 134),
          Offset(88, 134),
          Offset(88, 98),
        ],
        color: AppTheme.safeGreen,
        strokeWidth: 4.5,
      );
      _drawArrowLine(
        canvas,
        const <Offset>[
          Offset(196, 336),
          Offset(196, 286),
          Offset(426, 286),
          Offset(426, 138),
          Offset(552, 138),
          Offset(552, 98),
        ],
        color: AppTheme.warningAmber,
        strokeWidth: 3.6,
      );
    }

    if (showGear) {
      _drawBadge(canvas, const Offset(112, 120), 'PULL', AppTheme.alertCrimson);
      _drawBadge(canvas, const Offset(276, 134), 'AED', const Color(0xFF7C3AED));
      _drawBadge(canvas, const Offset(486, 134), 'EXT', AppTheme.warningAmber);
      _drawBadge(canvas, const Offset(196, 198), 'EXT', AppTheme.warningAmber);
    }

    // YOU marker
    canvas.drawCircle(
      const Offset(196, 336),
      10,
      Paint()..color = AppTheme.seedPrimary,
    );
    canvas.drawCircle(
      const Offset(196, 336),
      10,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawLabel(
      canvas,
      const Offset(196, 355),
      'YOU',
      color: isDark ? const Color(0xFF5EEAD4) : AppTheme.seedPrimary,
      fontSize: 9.5,
    );
  }

  void _drawBadge(Canvas canvas, Offset center, String text, Color color) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 34, height: 18),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = color);
    _drawLabel(canvas, center, text, color: Colors.white, fontSize: 8.5);
  }

  void _drawArrowLine(
    Canvas canvas,
    List<Offset> points, {
    required Color color,
    required double strokeWidth,
  }) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final prev = points[points.length - 2];
    final tip = points.last;
    final angle = math.atan2(tip.dy - prev.dy, tip.dx - prev.dx);
    const arrowLen = 10.0;
    const spread = 0.55;
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        tip.dx - arrowLen * math.cos(angle - spread),
        tip.dy - arrowLen * math.sin(angle - spread),
      )
      ..lineTo(
        tip.dx - arrowLen * math.cos(angle + spread),
        tip.dy - arrowLen * math.sin(angle + spread),
      )
      ..close();
    canvas.drawPath(head, Paint()..color = color);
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
  bool shouldRepaint(covariant _SafeExitMapPainter oldDelegate) {
    return oldDelegate.isGroundFloor != isGroundFloor ||
        oldDelegate.floorLabel != floorLabel ||
        oldDelegate.assemblyName != assemblyName ||
        oldDelegate.showRoutes != showRoutes ||
        oldDelegate.showGear != showGear ||
        oldDelegate.showHazards != showHazards ||
        oldDelegate.isDark != isDark;
  }
}

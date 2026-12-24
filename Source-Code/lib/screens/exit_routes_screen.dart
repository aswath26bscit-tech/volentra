import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/office_profile.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'assembly_points_screen.dart';
import 'safe_exit_map_screen.dart';
import 'settings_screen.dart';

enum ExitRouteOption {
  all('All'),
  primary('Primary'),
  alternate('Alternate'),
  refuge('Refuge');

  const ExitRouteOption(this.label);
  final String label;
}

class ExitRoutesScreen extends StatefulWidget {
  const ExitRoutesScreen({super.key, this.initialRoute = ExitRouteOption.all});

  final ExitRouteOption initialRoute;

  @override
  State<ExitRoutesScreen> createState() => _ExitRoutesScreenState();
}

class _ExitRoutesScreenState extends State<ExitRoutesScreen> {
  late ExitRouteOption _selectedRoute;

  @override
  void initState() {
    super.initState();
    _selectedRoute = widget.initialRoute;
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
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

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final profile = controller.profile;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final floorLabel =
        profile.floor.trim().isEmpty ? '4th Floor (Sample)' : profile.floor.trim();
    final primaryName = profile.primaryExit.trim().isEmpty
        ? 'Stairwell A (North-West)'
        : profile.primaryExit.trim();
    final alternateName = profile.alternateExit.trim().isEmpty
        ? 'Stairwell B (North-East)'
        : profile.alternateExit.trim();
    final assemblyName = profile.assemblyPoint.trim().isEmpty
        ? 'North Courtyard Assembly'
        : profile.assemblyPoint.trim();
    final emergencyNumber = profile.emergencyNumber.trim();

    final routeCards = <_RouteDetailData>[
      _RouteDetailData(
        option: ExitRouteOption.primary,
        title: 'Primary Route',
        exitName: primaryName,
        distanceLabel: '~38 m',
        timeLabel: '~45 sec',
        statusLabel: 'Clear',
        accent: AppTheme.safeGreen,
        icon: Icons.exit_to_app_rounded,
        directions: <String>[
          'Exit the workstation zone heading north via the Central Walkway.',
          'Turn left (west) into the North Corridor past the Area of Refuge.',
          'Enter $primaryName and descend using the handrail.',
          'Proceed directly to $assemblyName and check in.',
        ],
      ),
      _RouteDetailData(
        option: ExitRouteOption.alternate,
        title: 'Alternate Route',
        exitName: alternateName,
        distanceLabel: '~52 m',
        timeLabel: '~60 sec',
        statusLabel: 'Backup',
        accent: AppTheme.warningAmber,
        icon: Icons.alt_route_rounded,
        directions: <String>[
          'Move north to the South Corridor and turn right (east).',
          'Walk past the Conference Room and head north up the East Walkway.',
          'Turn right into the North Corridor away from the elevator lobby.',
          'Descend via $alternateName and regroup at $assemblyName.',
        ],
      ),
      _RouteDetailData(
        option: ExitRouteOption.refuge,
        title: 'Accessible / Refuge',
        exitName: 'Area of Refuge (North)',
        distanceLabel: '~26 m',
        timeLabel: 'Step-free',
        statusLabel: 'Assisted',
        accent: const Color(0xFF0284C7),
        icon: Icons.accessible_forward_rounded,
        directions: <String>[
          'Travel straight north along the wide step-free Central Walkway.',
          'Enter the protected fire-rated Area of Refuge beside Stairwell A.',
          'Use the refuge intercom or phone to alert floor warden & responders.',
          'Keep the doorway clear until evacuation assistance arrives.',
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Office Exit Routes'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AssemblyPointsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.groups_outlined, size: 18),
            label: const Text('Muster'),
          ),
          TextButton.icon(
            key: const Key('open_full_safe_map_button'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SafeExitMapScreen(),
                ),
              );
            },
            icon: const Icon(Icons.explore_outlined, size: 18),
            label: const Text('Full Map'),
          ),
          TextButton.icon(
            onPressed: _openSettings,
            icon: const Icon(Icons.edit_location_alt_outlined, size: 18),
            label: const Text('Edit'),
          ),
          const SizedBox(width: 8),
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
                _FloorHeaderStrip(
                  floorLabel: floorLabel,
                  zone: profile.zone.trim(),
                  assemblyName: assemblyName,
                  isCustomized: profile.hasExitDetails,
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ExitRouteOption.values.map((option) {
                      final selected = _selectedRoute == option;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: Key('route_chip_${option.name}'),
                          label: Text(option.label),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _selectedRoute = option);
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
                              Icons.map_outlined,
                              size: 18,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Floor Evacuation Schematic',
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
                                  ?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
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
                                maxScale: 3,
                                child: CustomPaint(
                                  painter: _FloorPlanPainter(
                                    selectedRoute: _selectedRoute,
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
                          runSpacing: 8,
                          children: const <Widget>[
                            _LegendDot(
                              color: AppTheme.safeGreen,
                              label: 'Primary Exit',
                            ),
                            _LegendDot(
                              color: AppTheme.warningAmber,
                              label: 'Alternate Exit',
                            ),
                            _LegendDot(
                              color: Color(0xFF0284C7),
                              label: 'Area of Refuge',
                            ),
                            _LegendDot(
                              color: AppTheme.alertCrimson,
                              label: 'Do Not Use Lift',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _NoElevatorAlertBanner(
                  emergencyNumber: emergencyNumber,
                  onCopy: emergencyNumber.isEmpty
                      ? null
                      : () => _copyEmergencyNumber(emergencyNumber),
                ),
                const SizedBox(height: 18),
                Text(
                  'Turn-by-Turn Exit Routes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                ...routeCards.map((data) {
                  final isHighlighted = _selectedRoute == ExitRouteOption.all ||
                      _selectedRoute == data.option;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RouteDetailCard(
                      data: data,
                      isHighlighted: isHighlighted,
                      isSelected: _selectedRoute == data.option,
                      onSelect: () {
                        setState(() {
                          _selectedRoute = _selectedRoute == data.option
                              ? ExitRouteOption.all
                              : data.option;
                        });
                      },
                    ),
                  );
                }),
                const SizedBox(height: 4),
                _SchematicDisclaimerCard(
                  profile: profile,
                  onEditProfile: _openSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FloorHeaderStrip extends StatelessWidget {
  const _FloorHeaderStrip({
    required this.floorLabel,
    required this.zone,
    required this.assemblyName,
    required this.isCustomized,
  });

  final String floorLabel;
  final String zone;
  final String assemblyName;
  final bool isCustomized;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const <Color>[Color(0xFF0D2F32), Color(0xFF134E4A)]
              : const <Color>[AppTheme.seedPrimary, Color(0xFF115E59)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: isDark
            ? Border.all(color: const Color(0xFF2DD4BF).withAlpha(55))
            : null,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(28),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.alt_route_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        zone.isEmpty ? floorLabel : '$floorLabel · $zone',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(32),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isCustomized ? 'Saved Plan' : 'Template',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Assembly Point: $assemblyName',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withAlpha(220),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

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
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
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

class _NoElevatorAlertBanner extends StatelessWidget {
  const _NoElevatorAlertBanner({
    required this.emergencyNumber,
    this.onCopy,
  });

  final String emergencyNumber;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final fg = isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppTheme.alertCrimson.withAlpha(isDark ? 36 : 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppTheme.alertCrimson.withAlpha(isDark ? 95 : 55),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Icon(Icons.elevator_outlined, color: fg, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Never use the central elevators during fire, smoke, or earthquake alarms. Use Stairwell A or B.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
              ),
            ),
            if (emergencyNumber.isNotEmpty && onCopy != null) ...<Widget>[
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: onCopy,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      AppTheme.alertCrimson.withAlpha(isDark ? 64 : 26),
                  foregroundColor: fg,
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: Text(emergencyNumber),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RouteDetailCard extends StatelessWidget {
  const _RouteDetailCard({
    required this.data,
    required this.isHighlighted,
    required this.isSelected,
    required this.onSelect,
  });

  final _RouteDetailData data;
  final bool isHighlighted;
  final bool isSelected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final opacity = isHighlighted ? 1.0 : 0.62;

    return Opacity(
      opacity: opacity,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            width: isSelected ? 1.8 : 1,
            color: isSelected
                ? data.accent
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
                  Container(width: 4, color: data.accent),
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
                                  color:
                                      data.accent.withAlpha(isDark ? 48 : 24),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  data.icon,
                                  color: data.accent,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      data.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      data.exitName,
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      data.accent.withAlpha(isDark ? 48 : 22),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  data.statusLabel,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: data.accent,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: <Widget>[
                              _RouteMetricChip(
                                icon: Icons.straighten_rounded,
                                label: data.distanceLabel,
                              ),
                              _RouteMetricChip(
                                icon: Icons.schedule_rounded,
                                label: data.timeLabel,
                              ),
                              _RouteMetricChip(
                                icon: Icons.touch_app_outlined,
                                label: isSelected
                                    ? 'Highlighted on map'
                                    : 'Tap to highlight',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...data.directions.asMap().entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 18,
                                    height: 18,
                                    margin: const EdgeInsets.only(top: 1),
                                    decoration: BoxDecoration(
                                      color: data.accent.withAlpha(32),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${entry.key + 1}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: data.accent,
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
                                          ?.copyWith(
                                            height: 1.38,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteMetricChip extends StatelessWidget {
  const _RouteMetricChip({required this.icon, required this.label});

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

class _SchematicDisclaimerCard extends StatelessWidget {
  const _SchematicDisclaimerCard({
    required this.profile,
    required this.onEditProfile,
  });

  final OfficeProfile profile;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withAlpha(150),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              profile.hasExitDetails
                  ? 'Schematic uses your saved exit names with a representative office layout. Always follow posted floor-exit signage on site.'
                  : 'Showing a representative office layout. Update your Office Profile to display your real floor, exits, and assembly point.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.38,
                  ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onEditProfile,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}

class _RouteDetailData {
  const _RouteDetailData({
    required this.option,
    required this.title,
    required this.exitName,
    required this.distanceLabel,
    required this.timeLabel,
    required this.statusLabel,
    required this.accent,
    required this.icon,
    required this.directions,
  });

  final ExitRouteOption option;
  final String title;
  final String exitName;
  final String distanceLabel;
  final String timeLabel;
  final String statusLabel;
  final Color accent;
  final IconData icon;
  final List<String> directions;
}

/// CustomPainter rendering a crisp 640x400 architectural office evacuation schematic.
class _FloorPlanPainter extends CustomPainter {
  const _FloorPlanPainter({
    required this.selectedRoute,
    required this.isDark,
  });

  static const double _designWidth = 640;
  static const double _designHeight = 400;

  final ExitRouteOption selectedRoute;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / _designWidth;
    final scaleY = size.height / _designHeight;
    final scale = math.min(scaleX, scaleY);
    final offsetX = (size.width - _designWidth * scale) / 2;
    final offsetY = (size.height - _designHeight * scale) / 2;

    canvas.save();
    canvas.translate(offsetX, offsetY);
    canvas.scale(scale, scale);

    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final corridorColor =
        isDark ? const Color(0xFF162133) : const Color(0xFFFFFFFF);
    final roomFill =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0);
    final wallColor =
        isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8);
    final textColor =
        isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B);
    final mutedTextColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    // Outer building slab (corridors default fill)
    final outerRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 24, 592, 352),
      const Radius.circular(12),
    );
    canvas.drawRRect(outerRect, Paint()..color = bgColor);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 28, 584, 344),
        const Radius.circular(8),
      ),
      Paint()..color = corridorColor,
    );

    // Helper to draw rooms
    void drawRoom(
      Rect rect, {
      required Color fill,
      required Color border,
      required String label,
      String? subtitle,
      Color? labelColor,
      double fontSize = 11.5,
    }) {
      canvas.drawRect(rect, Paint()..color = fill);
      canvas.drawRect(
        rect,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawCenteredLabel(
        canvas,
        rect.center,
        label,
        subtitle: subtitle,
        color: labelColor ?? textColor,
        subColor: labelColor?.withAlpha(210) ?? mutedTextColor,
        fontSize: fontSize,
      );
    }

    // North row rooms (y: 28..104)
    final primaryTint = AppTheme.safeGreen.withAlpha(isDark ? 65 : 36);
    final alternateTint = AppTheme.warningAmber.withAlpha(isDark ? 65 : 36);
    final refugeTint = const Color(0xFF0284C7).withAlpha(isDark ? 65 : 32);
    final elevatorTint = AppTheme.alertCrimson.withAlpha(isDark ? 65 : 28);

    drawRoom(
      const Rect.fromLTWH(28, 28, 120, 76),
      fill: primaryTint,
      border: AppTheme.safeGreen,
      label: 'EXIT A',
      subtitle: 'Primary Stairs',
      labelColor: isDark ? const Color(0xFF86EFAC) : AppTheme.safeGreen,
      fontSize: 13,
    );
    drawRoom(
      const Rect.fromLTWH(148, 28, 104, 76),
      fill: refugeTint,
      border: const Color(0xFF0284C7),
      label: 'REFUGE',
      subtitle: 'Accessible',
      labelColor: isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1),
      fontSize: 11.5,
    );
    drawRoom(
      const Rect.fromLTWH(252, 28, 136, 76),
      fill: elevatorTint,
      border: AppTheme.alertCrimson,
      label: 'ELEVATORS',
      subtitle: 'DO NOT USE',
      labelColor: isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson,
      fontSize: 11.5,
    );
    // Subtle diagonal cross on elevator block
    final crossPaint = Paint()
      ..color = AppTheme.alertCrimson.withAlpha(isDark ? 55 : 42)
      ..strokeWidth = 1.4;
    canvas.drawLine(const Offset(258, 34), const Offset(382, 98), crossPaint);
    canvas.drawLine(const Offset(382, 34), const Offset(258, 98), crossPaint);

    drawRoom(
      const Rect.fromLTWH(388, 28, 104, 76),
      fill: roomFill,
      border: wallColor,
      label: 'LOBBY',
      subtitle: 'Check-in',
      fontSize: 11,
    );
    drawRoom(
      const Rect.fromLTWH(492, 28, 120, 76),
      fill: alternateTint,
      border: AppTheme.warningAmber,
      label: 'EXIT B',
      subtitle: 'Alt. Stairs',
      labelColor: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
      fontSize: 13,
    );

    // Middle row rooms (y: 166..268) — corridors remain clear!
    drawRoom(
      const Rect.fromLTWH(28, 166, 136, 102),
      fill: roomFill,
      border: wallColor,
      label: 'RESTROOMS',
      subtitle: '& Utility',
    );
    drawRoom(
      const Rect.fromLTWH(228, 166, 168, 102),
      fill: roomFill,
      border: wallColor,
      label: 'CONFERENCE',
      subtitle: 'Room 4B',
    );
    drawRoom(
      const Rect.fromLTWH(456, 166, 156, 102),
      fill: roomFill,
      border: wallColor,
      label: 'PANTRY',
      subtitle: 'Break Area',
    );

    // Bottom row rooms (y: 304..372)
    drawRoom(
      const Rect.fromLTWH(28, 304, 428, 68),
      fill: roomFill.withAlpha(isDark ? 190 : 160),
      border: wallColor,
      label: '',
    );
    // Subtle desk markers in workstation zone
    final deskPaint = Paint()
      ..color = isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)
      ..style = PaintingStyle.fill;
    for (final x in <double>[52, 102, 256, 306, 356, 404]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 318, 36, 16),
          const Radius.circular(3),
        ),
        deskPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 344, 36, 16),
          const Radius.circular(3),
        ),
        deskPaint,
      );
    }
    _drawCenteredLabel(
      canvas,
      const Offset(332, 339),
      'WORKSTATIONS',
      color: mutedTextColor.withAlpha(180),
      fontSize: 10,
    );

    drawRoom(
      const Rect.fromLTWH(456, 304, 156, 68),
      fill: roomFill,
      border: wallColor,
      label: 'ARCHIVE',
      subtitle: '& Print Hub',
      fontSize: 11,
    );

    // Outer perimeter border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 28, 584, 344),
        const Radius.circular(8),
      ),
      Paint()
        ..color = wallColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    // Subtle corridor label
    _drawCenteredLabel(
      canvas,
      const Offset(320, 122),
      'NORTH CORRIDOR',
      color: mutedTextColor.withAlpha(155),
      fontSize: 9.5,
    );

    // Draw evacuation paths (staying strictly inside open corridors)
    final showAll = selectedRoute == ExitRouteOption.all;

    // 1. Accessible / Refuge route (offset slightly right on shared corridor)
    final refugeOffset = showAll ? 202.0 : 196.0;
    final refugeAlpha =
        showAll || selectedRoute == ExitRouteOption.refuge ? 255 : 48;
    _drawRoutePath(
      canvas,
      points: <Offset>[
        Offset(refugeOffset, 338),
        Offset(refugeOffset, 108),
        Offset(refugeOffset, 96),
      ],
      color: const Color(0xFF0284C7).withAlpha(refugeAlpha),
      strokeWidth: selectedRoute == ExitRouteOption.refuge ? 5.0 : 3.2,
      dashed: true,
    );

    // 2. Alternate route (Amber)
    final altAlpha =
        showAll || selectedRoute == ExitRouteOption.alternate ? 255 : 48;
    _drawRoutePath(
      canvas,
      points: const <Offset>[
        Offset(196, 338),
        Offset(196, 286),
        Offset(426, 286),
        Offset(426, 141),
        Offset(552, 141),
        Offset(552, 98),
      ],
      color: AppTheme.warningAmber.withAlpha(altAlpha),
      strokeWidth: selectedRoute == ExitRouteOption.alternate ? 5.2 : 3.4,
      dashed: true,
    );

    // 3. Primary route (Green — offset slightly left on shared corridor)
    final primaryOffset = showAll ? 190.0 : 196.0;
    final primaryAlpha =
        showAll || selectedRoute == ExitRouteOption.primary ? 255 : 48;
    _drawRoutePath(
      canvas,
      points: <Offset>[
        Offset(primaryOffset, 338),
        Offset(primaryOffset, 134),
        const Offset(88, 134),
        const Offset(88, 98),
      ],
      color: AppTheme.safeGreen.withAlpha(primaryAlpha),
      strokeWidth: selectedRoute == ExitRouteOption.primary ? 5.4 : 4.0,
      dashed: false,
    );

    // Draw "YOU" origin marker
    const youCenter = Offset(196, 338);
    canvas.drawCircle(
      youCenter,
      15,
      Paint()..color = AppTheme.seedPrimary.withAlpha(isDark ? 95 : 55),
    );
    canvas.drawCircle(
      youCenter,
      8.5,
      Paint()..color = AppTheme.seedPrimary,
    );
    canvas.drawCircle(
      youCenter,
      8.5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawCenteredLabel(
      canvas,
      const Offset(196, 360),
      'YOU',
      color: isDark ? const Color(0xFF5EEAD4) : AppTheme.seedPrimary,
      fontSize: 9.5,
    );

    canvas.restore();
  }

  void _drawRoutePath(
    Canvas canvas, {
    required List<Offset> points,
    required Color color,
    required double strokeWidth,
    required bool dashed,
  }) {
    if (points.length < 2) {
      return;
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (!dashed) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    } else {
      const dashLen = 8.0;
      const gapLen = 5.5;
      for (var i = 0; i < points.length - 1; i++) {
        final start = points[i];
        final end = points[i + 1];
        final dx = end.dx - start.dx;
        final dy = end.dy - start.dy;
        final dist = math.sqrt(dx * dx + dy * dy);
        if (dist == 0) {
          continue;
        }
        final ux = dx / dist;
        final uy = dy / dist;
        var pos = 0.0;
        while (pos < dist) {
          final segEnd = math.min(pos + dashLen, dist);
          canvas.drawLine(
            Offset(start.dx + ux * pos, start.dy + uy * pos),
            Offset(start.dx + ux * segEnd, start.dy + uy * segEnd),
            paint,
          );
          pos += dashLen + gapLen;
        }
      }
    }

    // Draw crisp arrow head at the destination end of the route
    final prev = points[points.length - 2];
    final tip = points.last;
    final angle = math.atan2(tip.dy - prev.dy, tip.dx - prev.dx);
    const arrowLen = 10.0;
    const spread = 0.55;
    final arrowPath = Path()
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
    canvas.drawPath(arrowPath, Paint()..color = color);
  }

  void _drawCenteredLabel(
    Canvas canvas,
    Offset center,
    String title, {
    String? subtitle,
    required Color color,
    Color? subColor,
    double fontSize = 11,
  }) {
    if (title.isEmpty) {
      return;
    }
    final titlePainter = TextPainter(
      text: TextSpan(
        text: title,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();

    if (subtitle == null || subtitle.isEmpty) {
      titlePainter.paint(
        canvas,
        Offset(
          center.dx - titlePainter.width / 2,
          center.dy - titlePainter.height / 2,
        ),
      );
      return;
    }

    final subPainter = TextPainter(
      text: TextSpan(
        text: subtitle,
        style: TextStyle(
          color: subColor ?? color,
          fontSize: 9.2,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();

    final totalHeight = titlePainter.height + subPainter.height + 2;
    titlePainter.paint(
      canvas,
      Offset(
        center.dx - titlePainter.width / 2,
        center.dy - totalHeight / 2,
      ),
    );
    subPainter.paint(
      canvas,
      Offset(
        center.dx - subPainter.width / 2,
        center.dy - totalHeight / 2 + titlePainter.height + 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _FloorPlanPainter oldDelegate) {
    return oldDelegate.selectedRoute != selectedRoute ||
        oldDelegate.isDark != isDark;
  }
}

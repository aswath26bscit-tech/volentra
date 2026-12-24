import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'exit_routes_screen.dart';
import 'guide_detail_screen.dart';

class FireSafetyScreen extends StatelessWidget {
  const FireSafetyScreen({super.key});

  static const List<_ProtocolCardData> _raceSteps = <_ProtocolCardData>[
    _ProtocolCardData(
      letter: 'R',
      title: 'Rescue',
      description:
          'Assist anyone in immediate danger only if you can do so without putting yourself at risk. Never re-enter a smoky room.',
      accent: AppTheme.alertCrimson,
      icon: Icons.health_and_safety_rounded,
    ),
    _ProtocolCardData(
      letter: 'A',
      title: 'Alarm',
      description:
          'Pull the nearest manual fire alarm station and call your local emergency number with floor, wing, and hazard details.',
      accent: Color(0xFFEA580C),
      icon: Icons.notifications_active_rounded,
    ),
    _ProtocolCardData(
      letter: 'C',
      title: 'Confine',
      description:
          'Close doors and windows behind you to slow heat and toxic smoke spread. Do not lock doors behind evacuees.',
      accent: AppTheme.warningAmber,
      icon: Icons.door_front_door_outlined,
    ),
    _ProtocolCardData(
      letter: 'E',
      title: 'Evacuate / Extinguish',
      description:
          'Exit immediately using stairwells. Only fight a small, contained fire if trained, with the right extinguisher, and your back to an open exit.',
      accent: AppTheme.seedPrimary,
      icon: Icons.exit_to_app_rounded,
    ),
  ];

  static const List<_ProtocolCardData> _passSteps = <_ProtocolCardData>[
    _ProtocolCardData(
      letter: 'P',
      title: 'Pull',
      description: 'Pull the pin to break the tamper seal.',
      accent: AppTheme.alertCrimson,
      icon: Icons.pan_tool_alt_outlined,
    ),
    _ProtocolCardData(
      letter: 'A',
      title: 'Aim',
      description: 'Aim low directly at the base of the flames.',
      accent: Color(0xFFEA580C),
      icon: Icons.gps_fixed_rounded,
    ),
    _ProtocolCardData(
      letter: 'S',
      title: 'Squeeze',
      description: 'Squeeze the lever slowly and evenly.',
      accent: AppTheme.warningAmber,
      icon: Icons.compress_rounded,
    ),
    _ProtocolCardData(
      letter: 'S',
      title: 'Sweep',
      description: 'Sweep side to side until flames are out.',
      accent: AppTheme.seedPrimary,
      icon: Icons.swap_horiz_rounded,
    ),
  ];

  static const List<_ExtinguisherClass> _extinguisherClasses =
      <_ExtinguisherClass>[
    _ExtinguisherClass(
      code: 'A',
      title: 'Ordinary Combustibles',
      examples: 'Paper, cardboard, wood, office furniture, fabrics',
      accent: AppTheme.safeGreen,
    ),
    _ExtinguisherClass(
      code: 'B',
      title: 'Flammable Liquids',
      examples: 'Cleaning solvents, oils, grease, paints, fuel',
      accent: AppTheme.alertCrimson,
    ),
    _ExtinguisherClass(
      code: 'C',
      title: 'Electrical Fires',
      examples: 'Servers, laptops, power strips, wiring, panels (CO₂ / dry chem)',
      accent: Color(0xFF0284C7),
    ),
    _ExtinguisherClass(
      code: 'K',
      title: 'Kitchen & Pantry Oils',
      examples: 'High-temperature cooking oils and fats in breakroom kitchens',
      accent: AppTheme.warningAmber,
    ),
  ];

  static const List<String> _doorAndSmokeRules = <String>[
    'Feel closed doors with the back of your hand before opening — if warm or hot, use your alternate stairwell.',
    'If smoke enters the corridor, drop low on hands and knees where air is cooler and visibility is clearer.',
    'If trapped in a room, shut the door, seal bottom gaps with coats or towels, call responders, and signal from the window.',
  ];

  static const List<String> _doItems = <String>[
    'Use stairwells calmly in single file and hold the handrail.',
    'Close fire doors behind you without locking them.',
    'Report missing colleagues or anyone in a refuge area to the floor warden.',
    'Stay clear of building entrances and fire lanes at the assembly point.',
  ];

  static const List<String> _dontItems = <String>[
    'Never use elevators during a fire or smoke alarm.',
    'Never pause to collect laptops, bags, jackets, or personal items.',
    'Never push through a dense smoke-filled stairwell.',
    'Never re-enter the building until emergency responders give the all-clear.',
  ];

  Future<void> _copyEmergencyNumber(BuildContext context, String number) async {
    await Clipboard.setData(ClipboardData(text: number));
    if (!context.mounted) {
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
    final emergencyNumber = profile.emergencyNumber.trim();
    final floorWarden = profile.floorWarden.trim();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fire Safety Instructions'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _FireHeroBanner(
                      onOpenFireGuide: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const GuideDetailScreen(guideId: 'guide-fire'),
                          ),
                        );
                      },
                      onOpenExitMap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ExitRoutesScreen(
                              initialRoute: ExitRouteOption.primary,
                            ),
                          ),
                        );
                      },
                    ),
                    if (emergencyNumber.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        color: AppTheme.alertCrimson
                            .withAlpha(isDark ? 36 : 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: AppTheme.alertCrimson
                                .withAlpha(isDark ? 95 : 55),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.phone_in_talk_rounded,
                                color: isDark
                                    ? const Color(0xFFFCA5A5)
                                    : AppTheme.alertCrimson,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Emergency #: $emergencyNumber',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    if (floorWarden.isNotEmpty)
                                      Text(
                                        'Floor Warden: $floorWarden',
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
                              FilledButton.tonalIcon(
                                onPressed: () => _copyEmergencyNumber(
                                  context,
                                  emergencyNumber,
                                ),
                                icon: const Icon(Icons.copy_rounded, size: 15),
                                label: const Text('Copy'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    const SectionHeader(title: 'R.A.C.E. Fire Response'),
                    const SizedBox(height: 10),
                    if (isWide)
                      Column(
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: _ProtocolTile(data: _raceSteps[0]),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ProtocolTile(data: _raceSteps[1]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: _ProtocolTile(data: _raceSteps[2]),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ProtocolTile(data: _raceSteps[3]),
                              ),
                            ],
                          ),
                        ],
                      )
                    else
                      Column(
                        children: _raceSteps
                            .map(
                              (step) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _ProtocolTile(data: step),
                              ),
                            )
                            .toList(growable: false),
                      ),
                    const SizedBox(height: 22),
                    const SectionHeader(title: 'P.A.S.S. Extinguisher Steps'),
                    const SizedBox(height: 4),
                    Text(
                      'Attempt only if the fire is small, contained, and your escape route is behind you.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(child: _PassMiniCard(data: _passSteps[0])),
                        const SizedBox(width: 10),
                        Expanded(child: _PassMiniCard(data: _passSteps[1])),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(child: _PassMiniCard(data: _passSteps[2])),
                        const SizedBox(width: 10),
                        Expanded(child: _PassMiniCard(data: _passSteps[3])),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const SectionHeader(title: 'Door Check & Smoke Safety'),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      color: scheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: scheme.outlineVariant
                              .withAlpha(isDark ? 120 : 180),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: _doorAndSmokeRules
                              .asMap()
                              .entries
                              .map((entry) {
                            final isLast =
                                entry.key == _doorAndSmokeRules.length - 1;
                            return Padding(
                              padding:
                                  EdgeInsets.only(bottom: isLast ? 0 : 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: AppTheme.warningAmber
                                          .withAlpha(isDark ? 52 : 28),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${entry.key + 1}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: isDark
                                                  ? const Color(0xFFFCD34D)
                                                  : const Color(0xFFB45309),
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                  ),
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
                            );
                          }).toList(growable: false),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SectionHeader(title: 'Fire Extinguisher Classes'),
                    const SizedBox(height: 10),
                    ..._extinguisherClasses.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ExtinguisherClassTile(item: item),
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: _QuickRulesCard(
                              title: 'Critical Do Rules',
                              items: _doItems,
                              isPositive: true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickRulesCard(
                              title: "Critical Don't Rules",
                              items: _dontItems,
                              isPositive: false,
                            ),
                          ),
                        ],
                      )
                    else ...<Widget>[
                      _QuickRulesCard(
                        title: 'Critical Do Rules',
                        items: _doItems,
                        isPositive: true,
                      ),
                      const SizedBox(height: 12),
                      _QuickRulesCard(
                        title: "Critical Don't Rules",
                        items: _dontItems,
                        isPositive: false,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FireHeroBanner extends StatelessWidget {
  const _FireHeroBanner({
    required this.onOpenFireGuide,
    required this.onOpenExitMap,
  });

  final VoidCallback onOpenFireGuide;
  final VoidCallback onOpenExitMap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const <Color>[Color(0xFF450A0A), Color(0xFF7F1D1D)]
              : const <Color>[Color(0xFFB91C1C), Color(0xFFDC2626)],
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
                  color: Colors.white.withAlpha(32),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Stay Calm. Evacuate First.',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Quick-reference fire response protocols for office occupants.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withAlpha(224),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.tonalIcon(
                onPressed: onOpenFireGuide,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF991B1B),
                  minimumSize: const Size(0, 38),
                ),
                icon: const Icon(Icons.checklist_rounded, size: 17),
                label: const Text('Evacuation Checklist'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenExitMap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withAlpha(150)),
                  minimumSize: const Size(0, 38),
                ),
                icon: const Icon(Icons.map_outlined, size: 17),
                label: const Text('Open Exit Map'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProtocolTile extends StatelessWidget {
  const _ProtocolTile({required this.data});

  final _ProtocolCardData data;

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
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: data.accent.withAlpha(isDark ? 52 : 24),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Center(
                child: Text(
                  data.letter,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: data.accent,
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
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          data.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Icon(data.icon, size: 18, color: data.accent),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
    );
  }
}

class _PassMiniCard extends StatelessWidget {
  const _PassMiniCard({required this.data});

  final _ProtocolCardData data;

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
          color: data.accent.withAlpha(isDark ? 95 : 60),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: data.accent.withAlpha(isDark ? 52 : 26),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      data.letter,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: data.accent,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    data.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              data.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtinguisherClassTile extends StatelessWidget {
  const _ExtinguisherClassTile({required this.item});

  final _ExtinguisherClass item;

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
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.accent.withAlpha(isDark ? 52 : 24),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Text(
                  item.code,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: item.accent,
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
                    'Class ${item.code} · ${item.title}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.examples,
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

class _QuickRulesCard extends StatelessWidget {
  const _QuickRulesCard({
    required this.title,
    required this.items,
    required this.isPositive,
  });

  final String title;
  final List<String> items;
  final bool isPositive;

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
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: fg, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...items.asMap().entries.map(
              (entry) => Padding(
                padding: EdgeInsets.only(
                  bottom: entry.key == items.length - 1 ? 0 : 8,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(icon, size: 15, color: fg),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.value,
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
    );
  }
}

class _ProtocolCardData {
  const _ProtocolCardData({
    required this.letter,
    required this.title,
    required this.description,
    required this.accent,
    required this.icon,
  });

  final String letter;
  final String title;
  final String description;
  final Color accent;
  final IconData icon;
}

class _ExtinguisherClass {
  const _ExtinguisherClass({
    required this.code,
    required this.title,
    required this.examples,
    required this.accent,
  });

  final String code;
  final String title;
  final String examples;
  final Color accent;
}

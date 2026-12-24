import 'package:flutter/material.dart';

import '../models/office_profile.dart';
import '../state/app_scope.dart';
import '../widgets/section_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _floorController = TextEditingController();
  final _zoneController = TextEditingController();
  final _primaryExitController = TextEditingController();
  final _alternateExitController = TextEditingController();
  final _assemblyPointController = TextEditingController();
  final _floorWardenController = TextEditingController();
  final _emergencyNumberController = TextEditingController();

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final profile = AppScope.of(context).profile;
      _floorController.text = profile.floor;
      _zoneController.text = profile.zone;
      _primaryExitController.text = profile.primaryExit;
      _alternateExitController.text = profile.alternateExit;
      _assemblyPointController.text = profile.assemblyPoint;
      _floorWardenController.text = profile.floorWarden;
      _emergencyNumberController.text = profile.emergencyNumber;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _floorController.dispose();
    _zoneController.dispose();
    _primaryExitController.dispose();
    _alternateExitController.dispose();
    _assemblyPointController.dispose();
    _floorWardenController.dispose();
    _emergencyNumberController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final controller = AppScope.of(context);
    final updated = OfficeProfile(
      floor: _floorController.text.trim(),
      zone: _zoneController.text.trim(),
      primaryExit: _primaryExitController.text.trim(),
      alternateExit: _alternateExitController.text.trim(),
      assemblyPoint: _assemblyPointController.text.trim(),
      floorWarden: _floorWardenController.text.trim(),
      emergencyNumber: _emergencyNumberController.text.trim(),
      themeMode: controller.themeMode,
    );
    await controller.updateProfile(updated);
    if (!mounted) {
      return;
    }
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Office profile saved offline.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Office Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const SectionHeader(title: 'Appearance'),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Choose how Office Exit looks on your device.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const <ButtonSegment<ThemeMode>>[
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto_outlined),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode_outlined),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode_outlined),
                        ),
                      ],
                      selected: <ThemeMode>{controller.themeMode},
                      onSelectionChanged: (selection) {
                        controller.updateThemeMode(selection.first);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Office Evacuation Details'),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const Key('profile_floor_field'),
                          controller: _floorController,
                          decoration: const InputDecoration(
                            labelText: 'Floor',
                            hintText: 'e.g. 4th Floor',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          key: const Key('profile_zone_field'),
                          controller: _zoneController,
                          decoration: const InputDecoration(
                            labelText: 'Zone / Wing',
                            hintText: 'e.g. East Wing',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('profile_primary_exit_field'),
                    controller: _primaryExitController,
                    decoration: const InputDecoration(
                      labelText: 'Primary Exit',
                      hintText: 'e.g. Stairwell A (next to pantry)',
                      prefixIcon: Icon(Icons.exit_to_app_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('profile_alternate_exit_field'),
                    controller: _alternateExitController,
                    decoration: const InputDecoration(
                      labelText: 'Alternate Exit',
                      hintText: 'e.g. Stairwell B (west corridor)',
                      prefixIcon: Icon(Icons.alt_route_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('profile_assembly_point_field'),
                    controller: _assemblyPointController,
                    decoration: const InputDecoration(
                      labelText: 'Assembly Point',
                      hintText: 'e.g. North courtyard flag pole',
                      prefixIcon: Icon(Icons.groups_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('profile_warden_field'),
                    controller: _floorWardenController,
                    decoration: const InputDecoration(
                      labelText: 'Floor Warden',
                      hintText: 'Name or desk extension',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('profile_emergency_number_field'),
                    controller: _emergencyNumberController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Local Emergency Number',
                      hintText: 'e.g. Security desk or 112 / 911',
                      prefixIcon: Icon(Icons.phone_in_talk_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('save_profile_button'),
                      onPressed: _saveProfile,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save Office Profile'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            elevation: 0,
            color: scheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.info_outline_rounded,
                      size: 20, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Office Exit provides general evacuation awareness only and does not replace your building\'s official emergency procedures or floor warden instructions.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/emergency_contact.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'settings_screen.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  EmergencyContactCategory? _selectedCategory;

  Future<void> _copyValue(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label: $value')),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _showAddContactSheet() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final roleController = TextEditingController();
    var selectedCategory = EmergencyContactCategory.security;
    String? errorMessage;

    final created = await showModalBottomSheet<EmergencyContact>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final viewInsets = MediaQuery.of(context).viewInsets;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                20 + viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Add Emergency Contact',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stored offline on this device for quick access during emergencies.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('contact_name_field'),
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Contact Name',
                        hintText: 'e.g. Main Security Desk',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('contact_phone_field'),
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone or Extension',
                        hintText: 'e.g. ext. 4010 or +1 555-0199',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<EmergencyContactCategory>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: EmergencyContactCategory.values
                          .map(
                            (category) =>
                                DropdownMenuItem<EmergencyContactCategory>(
                              value: category,
                              child: Text(category.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => selectedCategory = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('contact_role_field'),
                      controller: roleController,
                      decoration: const InputDecoration(
                        labelText: 'Location / Notes (optional)',
                        hintText: 'e.g. Ground Floor Lobby, 24/7',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    if (errorMessage != null) ...<Widget>[
                      const SizedBox(height: 10),
                      Text(
                        errorMessage!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.alertCrimson,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const Key('save_contact_button'),
                      onPressed: () {
                        final name = nameController.text.trim();
                        final phone = phoneController.text.trim();
                        if (name.isEmpty || phone.isEmpty) {
                          setSheetState(() {
                            errorMessage =
                                'Please enter both a name and a phone number or extension.';
                          });
                          return;
                        }
                        final contact = EmergencyContact(
                          id: 'contact_${DateTime.now().microsecondsSinceEpoch}',
                          name: name,
                          phone: phone,
                          category: selectedCategory,
                          roleOrLocation: roleController.text.trim(),
                        );
                        Navigator.of(sheetContext).pop(contact);
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save Contact'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    phoneController.dispose();
    roleController.dispose();

    if (created == null || !mounted) {
      return;
    }

    await AppScope.of(context).addContact(created);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${created.name}" to emergency contacts.')),
    );
  }

  Future<void> _deleteContact(EmergencyContact contact) async {
    await AppScope.of(context).removeContact(contact.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${contact.name}".')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final profile = controller.profile;
    final emergencyNumber = profile.emergencyNumber.trim();
    final floorWarden = profile.floorWarden.trim();
    final allContacts = controller.contacts;
    final filteredContacts = _selectedCategory == null
        ? allContacts
        : allContacts
            .where((item) => item.category == _selectedCategory)
            .toList(growable: false);
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: _openSettings,
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Profile'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_contact_fab'),
        onPressed: _showAddContactSheet,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Contact'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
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
                          ? const <Color>[Color(0xFF450A0A), Color(0xFF7F1D1D)]
                          : const <Color>[Color(0xFFB91C1C), Color(0xFFDC2626)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(32),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.phone_in_talk_rounded,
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
                              emergencyNumber.isEmpty
                                  ? 'Set Primary Emergency Number'
                                  : emergencyNumber,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              emergencyNumber.isEmpty
                                  ? 'Add your local emergency line or security desk in Office Profile.'
                                  : 'Primary office emergency number · ${allContacts.length} saved contact${allContacts.length == 1 ? '' : 's'}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withAlpha(225),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      if (emergencyNumber.isNotEmpty)
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              _copyValue('emergency number', emergencyNumber),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF991B1B),
                            minimumSize: const Size(0, 38),
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 15),
                          label: const Text('Copy'),
                        )
                      else
                        FilledButton.tonal(
                          onPressed: _openSettings,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF991B1B),
                            minimumSize: const Size(0, 38),
                          ),
                          child: const Text('Set'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Quick Emergency Numbers'),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _QuickDialTile(
                        key: const Key('quick_dial_112'),
                        number: '112',
                        label: 'Universal',
                        accent: AppTheme.alertCrimson,
                        icon: Icons.emergency_rounded,
                        onTap: () => _copyValue('universal emergency', '112'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickDialTile(
                        key: const Key('quick_dial_101'),
                        number: '101',
                        label: 'Fire & Rescue',
                        accent: const Color(0xFFEA580C),
                        icon: Icons.local_fire_department_rounded,
                        onTap: () => _copyValue('fire & rescue', '101'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _QuickDialTile(
                        key: const Key('quick_dial_102'),
                        number: '102 / 108',
                        label: 'Ambulance',
                        accent: AppTheme.safeGreen,
                        icon: Icons.medical_services_rounded,
                        onTap: () => _copyValue('ambulance', '102'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickDialTile(
                        key: const Key('quick_dial_100'),
                        number: '100',
                        label: 'Police',
                        accent: const Color(0xFF0284C7),
                        icon: Icons.local_police_outlined,
                        onTap: () => _copyValue('police', '100'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Core Safety Roles'),
                const SizedBox(height: 10),
                _BuiltInRoleTile(
                  icon: Icons.badge_outlined,
                  accent: AppTheme.seedPrimary,
                  title: 'Floor Warden',
                  subtitle: floorWarden.isNotEmpty
                      ? floorWarden
                      : 'Not assigned yet — add your warden in Office Profile.',
                  onTap: floorWarden.isEmpty
                      ? _openSettings
                      : () => _copyValue('floor warden', floorWarden),
                  actionIcon: floorWarden.isEmpty
                      ? Icons.edit_outlined
                      : Icons.copy_rounded,
                ),
                const SizedBox(height: 8),
                _BuiltInRoleTile(
                  icon: Icons.local_hospital_outlined,
                  accent: AppTheme.warningAmber,
                  title: 'General Emergency Services',
                  subtitle: 'Common international numbers: 112 / 911 / 999',
                  onTap: () => _copyValue('emergency services', '112'),
                  actionIcon: Icons.copy_rounded,
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: 'Saved Office Contacts',
                  trailing: Text(
                    '${allContacts.length} saved',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                      ),
                      ...EmergencyContactCategory.values.map((category) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(category.label),
                            selected: _selectedCategory == category,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = category),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (filteredContacts.isEmpty)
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
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            Icons.contacts_outlined,
                            size: 38,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _selectedCategory == null
                                ? 'No custom contacts saved yet'
                                : 'No ${_selectedCategory!.label.toLowerCase()} contacts',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Save your security desk, reception, first-aid room, and facilities numbers for fast offline access.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.tonalIcon(
                            onPressed: _showAddContactSheet,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add First Contact'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filteredContacts.map(
                    (contact) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SavedContactCard(
                        contact: contact,
                        onCopy: () => _copyValue(contact.name, contact.phone),
                        onDelete: () => _deleteContact(contact),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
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
                          'Confirm your site\'s exact emergency numbers with your building manager or posted safety plan.',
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

class _QuickDialTile extends StatelessWidget {
  const _QuickDialTile({
    super.key,
    required this.number,
    required this.label,
    required this.accent,
    required this.icon,
    required this.onTap,
  });

  final String number;
  final String label;
  final Color accent;
  final IconData icon;
  final VoidCallback onTap;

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
        side: BorderSide(color: accent.withAlpha(isDark ? 105 : 65)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withAlpha(isDark ? 52 : 24),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      number,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: accent,
                          ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.copy_rounded, size: 15, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _BuiltInRoleTile extends StatelessWidget {
  const _BuiltInRoleTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.actionIcon,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData actionIcon;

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
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accent.withAlpha(isDark ? 48 : 24),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        subtitle: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
        trailing: Icon(actionIcon, size: 19, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _SavedContactCard extends StatelessWidget {
  const _SavedContactCard({
    required this.contact,
    required this.onCopy,
    required this.onDelete,
  });

  final EmergencyContact contact;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  Color _accentFor(EmergencyContactCategory category) {
    switch (category) {
      case EmergencyContactCategory.emergency:
        return AppTheme.alertCrimson;
      case EmergencyContactCategory.security:
        return const Color(0xFF0284C7);
      case EmergencyContactCategory.warden:
        return AppTheme.seedPrimary;
      case EmergencyContactCategory.medical:
        return AppTheme.safeGreen;
      case EmergencyContactCategory.facilities:
        return AppTheme.warningAmber;
      case EmergencyContactCategory.other:
        return const Color(0xFF7C3AED);
    }
  }

  IconData _iconFor(EmergencyContactCategory category) {
    switch (category) {
      case EmergencyContactCategory.emergency:
        return Icons.emergency_rounded;
      case EmergencyContactCategory.security:
        return Icons.security_rounded;
      case EmergencyContactCategory.warden:
        return Icons.badge_outlined;
      case EmergencyContactCategory.medical:
        return Icons.medical_services_rounded;
      case EmergencyContactCategory.facilities:
        return Icons.engineering_rounded;
      case EmergencyContactCategory.other:
        return Icons.contact_phone_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = _accentFor(contact.category);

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
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withAlpha(isDark ? 48 : 24),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(_iconFor(contact.category), color: accent, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        contact.name,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withAlpha(isDark ? 44 : 20),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          contact.category.label,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: accent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.phone,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (contact.roleOrLocation.isNotEmpty)
                    Text(
                      contact.roleOrLocation,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Copy number',
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 19),
            ),
            IconButton(
              tooltip: 'Delete contact',
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

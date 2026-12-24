import 'package:flutter/material.dart';

import '../models/emergency_history_entry.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

class EmergencyHistoryScreen extends StatefulWidget {
  const EmergencyHistoryScreen({super.key});

  @override
  State<EmergencyHistoryScreen> createState() => _EmergencyHistoryScreenState();
}

class _EmergencyHistoryScreenState extends State<EmergencyHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  EmergencyHistoryCategory? _selectedCategory;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$minute';
  }

  Future<void> _confirmClearAll() async {
    final controller = AppScope.of(context);
    if (controller.emergencyHistory.isEmpty) {
      return;
    }

    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear emergency history?'),
        content: const Text(
          'This removes all saved emergency history entries stored locally on this device.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (shouldClear != true || !mounted) {
      return;
    }
    await controller.clearEmergencyHistory();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Emergency history cleared.')),
    );
  }

  Future<void> _showAddRecordSheet() async {
    final titleController = TextEditingController();
    final locationController = TextEditingController();
    final summaryController = TextEditingController();
    final durationController = TextEditingController();
    final evacueesController = TextEditingController();
    final authorController = TextEditingController(text: 'Safety Team');
    var selectedCategory = EmergencyHistoryCategory.fireDrill;
    var selectedOutcome = EmergencyHistoryOutcome.completed;
    String? errorText;

    final created = await showModalBottomSheet<EmergencyHistoryEntry>(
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
                      'Add Emergency History Record',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Log past drills, evacuations, or resolved incidents for offline review.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('history_title_field'),
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Event Title',
                        hintText: 'e.g. Floor 3 Fire Drill',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: DropdownButtonFormField<
                              EmergencyHistoryCategory>(
                            initialValue: selectedCategory,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: EmergencyHistoryCategory.values
                                .map(
                                  (cat) => DropdownMenuItem<
                                      EmergencyHistoryCategory>(
                                    value: cat,
                                    child: Text(cat.label),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (value) {
                              if (value != null) {
                                setSheetState(() => selectedCategory = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child:
                              DropdownButtonFormField<EmergencyHistoryOutcome>(
                            initialValue: selectedOutcome,
                            decoration: const InputDecoration(
                              labelText: 'Outcome',
                            ),
                            items: EmergencyHistoryOutcome.values
                                .map(
                                  (out) => DropdownMenuItem<
                                      EmergencyHistoryOutcome>(
                                    value: out,
                                    child: Text(out.label),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (value) {
                              if (value != null) {
                                setSheetState(() => selectedOutcome = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('history_location_field'),
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location / Zone',
                        hintText: 'e.g. Floor 3 → Zone A',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            key: const Key('history_duration_field'),
                            controller: durationController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Duration (min)',
                              hintText: 'e.g. 6',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const Key('history_evacuees_field'),
                            controller: evacueesController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Evacuees',
                              hintText: 'e.g. 65',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('history_summary_field'),
                      controller: summaryController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Summary & Lessons Learned',
                        hintText: 'Key observations, follow-up actions...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: authorController,
                      decoration: const InputDecoration(
                        labelText: 'Recorded By',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                    ),
                    if (errorText != null) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        errorText!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.alertCrimson,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const Key('save_history_button'),
                      onPressed: () {
                        final title = titleController.text.trim();
                        final location = locationController.text.trim();
                        if (title.isEmpty || location.isEmpty) {
                          setSheetState(() {
                            errorText =
                                'Please enter both an event title and location.';
                          });
                          return;
                        }
                        Navigator.of(sheetContext).pop(
                          EmergencyHistoryEntry(
                            id: 'hist_${DateTime.now().microsecondsSinceEpoch}',
                            title: title,
                            category: selectedCategory,
                            outcome: selectedOutcome,
                            location: location,
                            summary: summaryController.text.trim().isEmpty
                                ? 'No additional notes recorded.'
                                : summaryController.text.trim(),
                            occurredAt: DateTime.now(),
                            durationMinutes:
                                int.tryParse(durationController.text.trim()),
                            evacueesCount:
                                int.tryParse(evacueesController.text.trim()),
                            recordedBy: authorController.text.trim().isEmpty
                                ? 'Safety Team'
                                : authorController.text.trim(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save History Record'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    locationController.dispose();
    summaryController.dispose();
    durationController.dispose();
    evacueesController.dispose();
    authorController.dispose();

    if (created == null || !mounted) {
      return;
    }

    await AppScope.of(context).addEmergencyHistoryEntry(created);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved history record: ${created.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final entries = controller.emergencyHistory;
    final avgMin = controller.historyAverageDurationMinutes;
    final normalized = _query.trim().toLowerCase();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final filtered = entries.where((entry) {
      if (_selectedCategory != null && entry.category != _selectedCategory) {
        return false;
      }
      if (normalized.isEmpty) {
        return true;
      }
      return entry.title.toLowerCase().contains(normalized) ||
          entry.location.toLowerCase().contains(normalized) ||
          entry.summary.toLowerCase().contains(normalized) ||
          entry.recordedBy.toLowerCase().contains(normalized);
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency History Record'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Clear history',
            onPressed: entries.isEmpty ? null : _confirmClearAll,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_history_fab'),
        onPressed: _showAddRecordSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Record'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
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
                          Icons.history_edu_rounded,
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
                              'Evacuation & Incident Log',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            Text(
                              'Track drills, response times, and lessons learned offline.',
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
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _HistoryStatTile(
                        label: 'Records',
                        value: '${entries.length}',
                        accent: AppTheme.seedPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HistoryStatTile(
                        label: 'Drills',
                        value: '${controller.historyDrillsCount}',
                        accent: const Color(0xFF0284C7),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HistoryStatTile(
                        label: 'Avg Time',
                        value: avgMin == null ? '—' : '$avgMin min',
                        accent: AppTheme.safeGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('history_search_field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search events, location, or notes',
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
                      ...EmergencyHistoryCategory.values.map(
                        (category) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            key: Key('history_filter_${category.name}'),
                            label: Text(category.label),
                            selected: _selectedCategory == category,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = category),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionHeader(
                  title: 'Recorded Events',
                  trailing: Text(
                    '${filtered.length} shown',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ),
                const SizedBox(height: 10),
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
                            Icons.history_toggle_off_rounded,
                            size: 40,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entries.isEmpty
                                ? 'No history records yet'
                                : 'No matching history records',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap "Log Record" to capture drills, incidents, and evacuation timing.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HistoryEntryCard(
                        entry: entry,
                        timestampLabel: _formatDateTime(entry.occurredAt),
                        onDelete: () async {
                          await controller
                              .deleteEmergencyHistoryEntry(entry.id);
                          if (!context.mounted) {
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Removed "${entry.title}".'),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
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
                          'Initial entries are representative sample records stored locally. Replace or delete them as your office logs real drills and events.',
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

class _HistoryStatTile extends StatelessWidget {
  const _HistoryStatTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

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
        side: BorderSide(color: accent.withAlpha(isDark ? 95 : 55)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: <Widget>[
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryEntryCard extends StatelessWidget {
  const _HistoryEntryCard({
    required this.entry,
    required this.timestampLabel,
    required this.onDelete,
  });

  final EmergencyHistoryEntry entry;
  final String timestampLabel;
  final VoidCallback onDelete;

  Color _accentFor(EmergencyHistoryCategory category) {
    switch (category) {
      case EmergencyHistoryCategory.evacuation:
        return AppTheme.alertCrimson;
      case EmergencyHistoryCategory.fireDrill:
        return const Color(0xFF0284C7);
      case EmergencyHistoryCategory.medical:
        return AppTheme.safeGreen;
      case EmergencyHistoryCategory.powerOutage:
        return const Color(0xFF7C3AED);
      case EmergencyHistoryCategory.hazard:
        return AppTheme.warningAmber;
      case EmergencyHistoryCategory.allClear:
        return AppTheme.safeGreen;
    }
  }

  IconData _iconFor(EmergencyHistoryCategory category) {
    switch (category) {
      case EmergencyHistoryCategory.evacuation:
        return Icons.directions_run_rounded;
      case EmergencyHistoryCategory.fireDrill:
        return Icons.local_fire_department_rounded;
      case EmergencyHistoryCategory.medical:
        return Icons.medical_services_rounded;
      case EmergencyHistoryCategory.powerOutage:
        return Icons.bolt_rounded;
      case EmergencyHistoryCategory.hazard:
        return Icons.warning_amber_rounded;
      case EmergencyHistoryCategory.allClear:
        return Icons.verified_rounded;
    }
  }

  Color _outcomeColor(EmergencyHistoryOutcome outcome) {
    switch (outcome) {
      case EmergencyHistoryOutcome.completed:
        return const Color(0xFF0284C7);
      case EmergencyHistoryOutcome.resolved:
        return AppTheme.safeGreen;
      case EmergencyHistoryOutcome.escalated:
        return AppTheme.alertCrimson;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = _accentFor(entry.category);
    final outcomeAccent = _outcomeColor(entry.outcome);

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
              Container(width: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: accent.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _iconFor(entry.category),
                              color: accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  entry.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${entry.location} · $timestampLabel',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: outcomeAccent.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              entry.outcome.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: outcomeAccent,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.summary,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              height: 1.4,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: <Widget>[
                                _MetaPill(
                                  icon: Icons.label_outline_rounded,
                                  label: entry.category.label,
                                ),
                                if (entry.durationMinutes != null)
                                  _MetaPill(
                                    icon: Icons.schedule_rounded,
                                    label: '${entry.durationMinutes} min',
                                  ),
                                if (entry.evacueesCount != null)
                                  _MetaPill(
                                    icon: Icons.groups_outlined,
                                    label: '${entry.evacueesCount} evacuees',
                                  ),
                                _MetaPill(
                                  icon: Icons.badge_outlined,
                                  label: entry.recordedBy,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete record',
                            onPressed: onDelete,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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

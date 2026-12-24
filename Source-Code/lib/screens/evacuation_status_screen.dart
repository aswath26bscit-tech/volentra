import 'package:flutter/material.dart';

import '../models/employee_status.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

class EvacuationStatusScreen extends StatefulWidget {
  const EvacuationStatusScreen({super.key});

  @override
  State<EvacuationStatusScreen> createState() => _EvacuationStatusScreenState();
}

class _EvacuationStatusScreenState extends State<EvacuationStatusScreen> {
  final TextEditingController _searchController = TextEditingController();
  EvacuationStatus? _selectedFilter;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _confirmResetRollCall() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset roll call statuses?'),
        content: const Text(
          'This sets every employee back to Unaccounted so you can start a fresh drill or evacuation headcount.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (shouldReset != true || !mounted) {
      return;
    }
    await AppScope.of(context).resetAllEmployeeStatuses();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Roll call reset to Unaccounted.')),
    );
  }

  Future<void> _showAddEmployeeSheet() async {
    final nameController = TextEditingController();
    final deptController = TextEditingController();
    final floorController = TextEditingController(text: 'Floor 4');
    final noteController = TextEditingController();
    var status = EvacuationStatus.unaccounted;
    String? errorText;

    final created = await showModalBottomSheet<EmployeeStatusEntry>(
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
                      'Add Employee to Roll Call',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('employee_name_field'),
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Employee Name',
                        hintText: 'e.g. Jordan Kim',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            key: const Key('employee_dept_field'),
                            controller: deptController,
                            decoration: const InputDecoration(
                              labelText: 'Team / Dept',
                              hintText: 'e.g. Support',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const Key('employee_floor_field'),
                            controller: floorController,
                            decoration: const InputDecoration(
                              labelText: 'Floor',
                              hintText: 'e.g. Floor 4',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<EvacuationStatus>(
                      initialValue: status,
                      decoration: const InputDecoration(
                        labelText: 'Initial Status',
                      ),
                      items: EvacuationStatus.values
                          .map(
                            (value) => DropdownMenuItem<EvacuationStatus>(
                              value: value,
                              child: Text(value.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => status = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('employee_note_field'),
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Location Note (optional)',
                        hintText: 'e.g. Zone A — North Courtyard',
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
                      key: const Key('save_employee_status_button'),
                      onPressed: () {
                        final name = nameController.text.trim();
                        if (name.isEmpty) {
                          setSheetState(() {
                            errorText = 'Please enter the employee name.';
                          });
                          return;
                        }
                        Navigator.of(sheetContext).pop(
                          EmployeeStatusEntry(
                            id: 'emp_${DateTime.now().microsecondsSinceEpoch}',
                            name: name,
                            department: deptController.text.trim().isEmpty
                                ? 'General'
                                : deptController.text.trim(),
                            floor: floorController.text.trim().isEmpty
                                ? 'Office'
                                : floorController.text.trim(),
                            status: status,
                            locationNote: noteController.text.trim(),
                            updatedAt: DateTime.now(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Add Employee'),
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
    deptController.dispose();
    floorController.dispose();
    noteController.dispose();

    if (created == null || !mounted) {
      return;
    }
    await AppScope.of(context).addEmployeeStatus(created);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${created.name} to roll call.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final all = controller.employeeStatuses;
    final total = all.length;
    final safeCount = controller.safeEmployeesCount;
    final evacuatingCount = controller.evacuatingEmployeesCount;
    final helpCount = controller.needsHelpEmployeesCount;
    final unaccountedCount = controller.unaccountedEmployeesCount;
    final safeRatio = total == 0 ? 0.0 : safeCount / total;
    final normalized = _query.trim().toLowerCase();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final filtered = all.where((entry) {
      if (_selectedFilter != null && entry.status != _selectedFilter) {
        return false;
      }
      if (normalized.isEmpty) {
        return true;
      }
      return entry.name.toLowerCase().contains(normalized) ||
          entry.department.toLowerCase().contains(normalized) ||
          entry.floor.toLowerCase().contains(normalized) ||
          entry.locationNote.toLowerCase().contains(normalized);
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Evacuation Status'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Reset roll call',
            onPressed: all.isEmpty ? null : _confirmResetRollCall,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_employee_status_fab'),
        onPressed: _showAddEmployeeSheet,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Employee'),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(28),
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
                                  'Headcount & Roll Call',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                Text(
                                  '$safeCount of $total employees marked Safe',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Colors.white.withAlpha(224),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${(safeRatio * 100).round()}%',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: safeRatio.clamp(0.0, 1.0),
                          minHeight: 7,
                          backgroundColor: Colors.white.withAlpha(46),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF4ADE80),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _HeadcountMiniCard(
                        label: 'Safe',
                        count: safeCount,
                        accent: AppTheme.safeGreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HeadcountMiniCard(
                        label: 'Evacuating',
                        count: evacuatingCount,
                        accent: AppTheme.warningAmber,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HeadcountMiniCard(
                        label: 'Needs Help',
                        count: helpCount,
                        accent: AppTheme.alertCrimson,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _HeadcountMiniCard(
                        label: 'Unknown',
                        count: unaccountedCount,
                        accent: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search employee, department, or floor',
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
                          label: Text('All ($total)'),
                          selected: _selectedFilter == null,
                          onSelected: (_) =>
                              setState(() => _selectedFilter = null),
                        ),
                      ),
                      ...EvacuationStatus.values.map((status) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(status.label),
                            selected: _selectedFilter == status,
                            onSelected: (_) =>
                                setState(() => _selectedFilter = status),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionHeader(
                  title: 'Occupant Roster',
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
                    child: const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text('No matching employees found.'),
                      ),
                    ),
                  )
                else
                  ...filtered.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _EmployeeStatusCard(
                        entry: entry,
                        timeLabel: _formatTime(entry.updatedAt),
                        onChangeStatus: (newStatus) {
                          controller.updateEmployeeStatus(entry.id, newStatus);
                        },
                        onDelete: () =>
                            controller.removeEmployeeStatus(entry.id),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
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
                          'Offline local roll-call tracker for drills and floor wardens. Does not sync across devices or replace official building accountability procedures.',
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

class _HeadcountMiniCard extends StatelessWidget {
  const _HeadcountMiniCard({
    required this.label,
    required this.count,
    required this.accent,
  });

  final String label;
  final int count;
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
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: accent.withAlpha(isDark ? 95 : 55)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          children: <Widget>[
            Text(
              '$count',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmployeeStatusCard extends StatelessWidget {
  const _EmployeeStatusCard({
    required this.entry,
    required this.timeLabel,
    required this.onChangeStatus,
    required this.onDelete,
  });

  final EmployeeStatusEntry entry;
  final String timeLabel;
  final ValueChanged<EvacuationStatus> onChangeStatus;
  final VoidCallback onDelete;

  Color _colorFor(EvacuationStatus status) {
    switch (status) {
      case EvacuationStatus.safe:
        return AppTheme.safeGreen;
      case EvacuationStatus.evacuating:
        return AppTheme.warningAmber;
      case EvacuationStatus.needsHelp:
        return AppTheme.alertCrimson;
      case EvacuationStatus.unaccounted:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = _colorFor(entry.status);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: entry.status == EvacuationStatus.needsHelp
              ? AppTheme.alertCrimson
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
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
                        children: <Widget>[
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: accent.withAlpha(isDark ? 56 : 26),
                            child: Text(
                              entry.name.isEmpty
                                  ? '?'
                                  : entry.name[0].toUpperCase(),
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  entry.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${entry.department} · ${entry.floor} · Updated $timeLabel',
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
                          IconButton(
                            tooltip: 'Remove from roster',
                            onPressed: onDelete,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      if (entry.locationNote.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          entry.locationNote,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: EvacuationStatus.values.map((status) {
                          final selected = entry.status == status;
                          final chipAccent = _colorFor(status);
                          return ChoiceChip(
                            key: Key('emp_status_${entry.id}_${status.name}'),
                            label: Text(
                              status.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : null,
                              ),
                            ),
                            selected: selected,
                            selectedColor: chipAccent,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => onChangeStatus(status),
                          );
                        }).toList(growable: false),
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

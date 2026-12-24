import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/incident_report.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

class EmergencyReportingScreen extends StatefulWidget {
  const EmergencyReportingScreen({super.key});

  @override
  State<EmergencyReportingScreen> createState() =>
      _EmergencyReportingScreenState();
}

class _EmergencyReportingScreenState extends State<EmergencyReportingScreen> {
  IncidentStatus? _selectedStatus;

  String _formatTimestamp(DateTime dateTime) {
    final dt = dateTime.toLocal();
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day $hour:$minute';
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

  Future<void> _showNewReportSheet() async {
    final profile = AppScope.of(context).profile;
    final titleController = TextEditingController();
    final locationController = TextEditingController(
      text: profile.floor.trim().isEmpty
          ? ''
          : (profile.zone.trim().isEmpty
              ? 'Floor ${profile.floor.trim()}'
              : 'Floor ${profile.floor.trim()}, ${profile.zone.trim()}'),
    );
    final descriptionController = TextEditingController();
    final reporterController = TextEditingController();
    var selectedType = IncidentType.blockedExit;
    var selectedSeverity = IncidentSeverity.high;
    String? errorText;

    final created = await showModalBottomSheet<IncidentReport>(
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
                      'Submit Incident / Hazard Report',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Saved offline on this device for your floor warden and safety log.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('report_title_field'),
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Incident Title',
                        hintText: 'e.g. Boxes blocking Stairwell A',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<IncidentType>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Incident Category',
                      ),
                      items: IncidentType.values
                          .map(
                            (type) => DropdownMenuItem<IncidentType>(
                              value: type,
                              child: Text(type.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => selectedType = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Severity',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    SegmentedButton<IncidentSeverity>(
                      segments: const <ButtonSegment<IncidentSeverity>>[
                        ButtonSegment<IncidentSeverity>(
                          value: IncidentSeverity.moderate,
                          label: Text('Moderate'),
                        ),
                        ButtonSegment<IncidentSeverity>(
                          value: IncidentSeverity.high,
                          label: Text('High'),
                        ),
                        ButtonSegment<IncidentSeverity>(
                          value: IncidentSeverity.critical,
                          label: Text('Critical'),
                        ),
                      ],
                      selected: <IncidentSeverity>{selectedSeverity},
                      onSelectionChanged: (selection) {
                        setSheetState(() => selectedSeverity = selection.first);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('report_location_field'),
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location / Floor / Zone',
                        hintText: 'e.g. 4th Floor, North Corridor',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('report_description_field'),
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Details',
                        hintText: 'Describe the hazard or immediate risk...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('report_by_field'),
                      controller: reporterController,
                      decoration: const InputDecoration(
                        labelText: 'Reported By (optional)',
                        hintText: 'Name or team',
                        prefixIcon: Icon(Icons.person_outline_rounded),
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
                      key: const Key('submit_report_button'),
                      onPressed: () {
                        final title = titleController.text.trim();
                        final location = locationController.text.trim();
                        if (title.isEmpty || location.isEmpty) {
                          setSheetState(() {
                            errorText =
                                'Please provide both a title and a location.';
                          });
                          return;
                        }
                        Navigator.of(sheetContext).pop(
                          IncidentReport(
                            id: 'report_${DateTime.now().microsecondsSinceEpoch}',
                            title: title,
                            type: selectedType,
                            severity: selectedSeverity,
                            status: IncidentStatus.open,
                            location: location,
                            description: descriptionController.text.trim().isEmpty
                                ? 'No additional details provided.'
                                : descriptionController.text.trim(),
                            reportedBy: reporterController.text.trim(),
                            reportedAt: DateTime.now(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Submit Report'),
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
    descriptionController.dispose();
    reporterController.dispose();

    if (created == null || !mounted) {
      return;
    }

    await AppScope.of(context).submitIncidentReport(created);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Submitted report: ${created.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final reports = controller.incidentReports;
    final emergencyNumber = controller.profile.emergencyNumber.trim();
    final openCount =
        reports.where((item) => item.status == IncidentStatus.open).length;
    final reviewCount = reports
        .where((item) => item.status == IncidentStatus.inProgress)
        .length;
    final resolvedCount =
        reports.where((item) => item.status == IncidentStatus.resolved).length;
    final filtered = _selectedStatus == null
        ? reports
        : reports
            .where((item) => item.status == _selectedStatus)
            .toList(growable: false);
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Reporting'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new_report_fab'),
        onPressed: _showNewReportSheet,
        icon: const Icon(Icons.report_gmailerrorred_rounded),
        label: const Text('New Report'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: AppTheme.alertCrimson.withAlpha(isDark ? 36 : 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: AppTheme.alertCrimson.withAlpha(isDark ? 95 : 55),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.warning_amber_rounded,
                          color: isDark
                              ? const Color(0xFFFCA5A5)
                              : AppTheme.alertCrimson,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            emergencyNumber.isEmpty
                                ? 'For immediate danger, call your local emergency number first. Reports saved here stay offline for tracking.'
                                : 'For immediate danger, call $emergencyNumber first. Reports saved here stay offline for tracking.',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                    ),
                          ),
                        ),
                        if (emergencyNumber.isNotEmpty) ...<Widget>[
                          const SizedBox(width: 8),
                          FilledButton.tonalIcon(
                            onPressed: () =>
                                _copyEmergencyNumber(emergencyNumber),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.alertCrimson
                                  .withAlpha(isDark ? 64 : 26),
                              foregroundColor: isDark
                                  ? const Color(0xFFFCA5A5)
                                  : AppTheme.alertCrimson,
                              minimumSize: const Size(0, 34),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 14),
                            label: const Text('Copy'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _StatusKpiCard(
                        label: 'Open',
                        count: openCount,
                        accent: AppTheme.alertCrimson,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatusKpiCard(
                        label: 'In Review',
                        count: reviewCount,
                        accent: AppTheme.warningAmber,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatusKpiCard(
                        label: 'Resolved',
                        count: resolvedCount,
                        accent: AppTheme.safeGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Submitted Reports',
                  trailing: Text(
                    '${reports.length} total',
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
                          selected: _selectedStatus == null,
                          onSelected: (_) =>
                              setState(() => _selectedStatus = null),
                        ),
                      ),
                      ...IncidentStatus.values.map(
                        (status) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(status.label),
                            selected: _selectedStatus == status,
                            onSelected: (_) =>
                                setState(() => _selectedStatus = status),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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
                            Icons.assignment_outlined,
                            size: 40,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _selectedStatus == null
                                ? 'No incidents reported yet'
                                : 'No ${_selectedStatus!.label.toLowerCase()} reports',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Document blocked exits, electrical issues, spills, or medical incidents for your safety team.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.tonalIcon(
                            onPressed: _showNewReportSheet,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Log First Report'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map(
                    (report) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _IncidentReportCard(
                        report: report,
                        timestampLabel: _formatTimestamp(report.reportedAt),
                        onUpdateStatus: (status) =>
                            controller.updateIncidentStatus(report.id, status),
                        onDelete: () async {
                          await controller.deleteIncidentReport(report.id);
                          if (!context.mounted) {
                            return;
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Deleted report "${report.title}".'),
                            ),
                          );
                        },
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

class _StatusKpiCard extends StatelessWidget {
  const _StatusKpiCard({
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
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(isDark ? 95 : 55)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          children: <Widget>[
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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

class _IncidentReportCard extends StatelessWidget {
  const _IncidentReportCard({
    required this.report,
    required this.timestampLabel,
    required this.onUpdateStatus,
    required this.onDelete,
  });

  final IncidentReport report;
  final String timestampLabel;
  final ValueChanged<IncidentStatus> onUpdateStatus;
  final VoidCallback onDelete;

  Color _severityColor(IncidentSeverity severity) {
    switch (severity) {
      case IncidentSeverity.critical:
        return AppTheme.alertCrimson;
      case IncidentSeverity.high:
        return AppTheme.warningAmber;
      case IncidentSeverity.moderate:
        return AppTheme.seedPrimary;
    }
  }

  Color _statusColor(IncidentStatus status) {
    switch (status) {
      case IncidentStatus.open:
        return AppTheme.alertCrimson;
      case IncidentStatus.inProgress:
        return AppTheme.warningAmber;
      case IncidentStatus.resolved:
        return AppTheme.safeGreen;
    }
  }

  IconData _typeIcon(IncidentType type) {
    switch (type) {
      case IncidentType.fire:
        return Icons.local_fire_department_rounded;
      case IncidentType.blockedExit:
        return Icons.block_rounded;
      case IncidentType.electrical:
        return Icons.electrical_services_rounded;
      case IncidentType.medical:
        return Icons.medical_services_rounded;
      case IncidentType.spill:
        return Icons.water_drop_outlined;
      case IncidentType.security:
        return Icons.security_rounded;
      case IncidentType.other:
        return Icons.report_problem_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final sevColor = _severityColor(report.severity);
    final statusColor = _statusColor(report.status);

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
              Container(width: 4, color: sevColor),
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
                              color: sevColor.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _typeIcon(report.type),
                              color: sevColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  report.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${report.type.label} · ${report.location}',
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
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              report.status.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        report.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              height: 1.4,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        report.reportedBy.isEmpty
                            ? 'Logged $timestampLabel · ${report.severity.label}'
                            : 'By ${report.reportedBy} · $timestampLabel · ${report.severity.label}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          if (report.status == IncidentStatus.open)
                            FilledButton.tonal(
                              onPressed: () =>
                                  onUpdateStatus(IncidentStatus.inProgress),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                              ),
                              child: const Text('Mark In Review'),
                            ),
                          if (report.status != IncidentStatus.resolved)
                            FilledButton.tonalIcon(
                              key: Key('resolve_report_${report.id}'),
                              onPressed: () =>
                                  onUpdateStatus(IncidentStatus.resolved),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.safeGreen
                                    .withAlpha(isDark ? 52 : 24),
                                foregroundColor: isDark
                                    ? const Color(0xFF86EFAC)
                                    : AppTheme.safeGreen,
                                minimumSize: const Size(0, 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                              ),
                              icon: const Icon(Icons.check_rounded, size: 15),
                              label: const Text('Resolve'),
                            )
                          else
                            OutlinedButton(
                              onPressed: () =>
                                  onUpdateStatus(IncidentStatus.open),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 34),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                              ),
                              child: const Text('Reopen'),
                            ),
                          IconButton(
                            tooltip: 'Delete report',
                            onPressed: onDelete,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 19,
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

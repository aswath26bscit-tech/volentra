import 'package:flutter/material.dart';

import '../models/fire_alert.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'evacuation_checklist_screen.dart';
import 'exit_routes_screen.dart';
import 'fire_safety_screen.dart';

class FireAlertsScreen extends StatefulWidget {
  const FireAlertsScreen({super.key});

  @override
  State<FireAlertsScreen> createState() => _FireAlertsScreenState();
}

class _FireAlertsScreenState extends State<FireAlertsScreen> {
  FireAlertSeverity? _selectedSeverity;

  String _formatTimestamp(DateTime dateTime) {
    final dt = dateTime.toLocal();
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day $hour:$minute';
  }

  Future<void> _confirmTriggerEmergency() async {
    final controller = AppScope.of(context);
    final defaultLocation = controller.profile.floor.trim().isEmpty
        ? 'Office Floor'
        : 'Floor ${controller.profile.floor.trim()}';
    final locationController = TextEditingController(text: defaultLocation);
    final messageController = TextEditingController(
      text:
          'Evacuate calmly via the nearest clear stairwell. Never use elevators.',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Trigger Fire Emergency Alert?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'This activates an in-app local fire alert banner and records the event in your logbook. It does NOT notify external fire services.',
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('trigger_alert_location_field'),
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Location / Floor',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('trigger_alert_message_field'),
                controller: messageController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Instruction',
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const Key('confirm_trigger_emergency_button'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.alertCrimson,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Activate Alert'),
            ),
          ],
        );
      },
    );

    final location = locationController.text.trim();
    final message = messageController.text.trim();
    locationController.dispose();
    messageController.dispose();

    if (confirmed != true || !mounted) {
      return;
    }

    await controller.triggerFireEmergency(
      location: location,
      message: message,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Active Fire Emergency Alert turned on locally.'),
      ),
    );
  }

  Future<void> _showCreateAlertSheet() async {
    final titleController = TextEditingController();
    final locationController = TextEditingController();
    final messageController = TextEditingController();
    var severity = FireAlertSeverity.drill;
    String? errorText;

    final created = await showModalBottomSheet<FireAlert>(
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
                      'Post Safety Alert',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const Key('new_alert_title_field'),
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Alert Title',
                        hintText: 'e.g. Stairwell B Maintenance',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('new_alert_location_field'),
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location / Zone',
                        hintText: 'e.g. 3rd Floor, West Wing',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<FireAlertSeverity>(
                      initialValue: severity,
                      decoration: const InputDecoration(
                        labelText: 'Severity',
                      ),
                      items: FireAlertSeverity.values
                          .map(
                            (value) => DropdownMenuItem<FireAlertSeverity>(
                              value: value,
                              child: Text(value.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => severity = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('new_alert_message_field'),
                      controller: messageController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Message',
                        hintText: 'Action occupants should take...',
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
                      key: const Key('save_alert_button'),
                      onPressed: () {
                        final title = titleController.text.trim();
                        final message = messageController.text.trim();
                        if (title.isEmpty || message.isEmpty) {
                          setSheetState(() {
                            errorText =
                                'Please enter both an alert title and message.';
                          });
                          return;
                        }
                        Navigator.of(sheetContext).pop(
                          FireAlert(
                            id: 'custom_alert_${DateTime.now().microsecondsSinceEpoch}',
                            title: title,
                            message: message,
                            location: locationController.text.trim().isEmpty
                                ? 'All Floors'
                                : locationController.text.trim(),
                            severity: severity,
                            issuedAt: DateTime.now(),
                            isAcknowledged:
                                severity == FireAlertSeverity.allClear,
                            isActive: severity == FireAlertSeverity.emergency,
                          ),
                        );
                      },
                      icon: const Icon(Icons.campaign_rounded),
                      label: const Text('Publish Local Alert'),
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
    messageController.dispose();

    if (created == null || !mounted) {
      return;
    }
    await AppScope.of(context).addFireAlert(created);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Posted alert: ${created.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final alerts = controller.fireAlerts;
    final activeAlert = controller.activeEmergencyAlert;
    final filtered = _selectedSeverity == null
        ? alerts
        : alerts
            .where((alert) => alert.severity == _selectedSeverity)
            .toList(growable: false);
    final hasResolved =
        alerts.any((alert) => alert.isAcknowledged && !alert.isActive);
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fire Emergency Alerts'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Clear acknowledged alerts',
            onPressed: hasResolved
                ? () async {
                    await controller.clearAcknowledgedAlerts();
                    if (!context.mounted) {
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cleared acknowledged alerts.'),
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.cleaning_services_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_alert_fab'),
        onPressed: _showCreateAlertSheet,
        icon: const Icon(Icons.add_alert_rounded),
        label: const Text('New Alert'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 940),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (activeAlert != null)
                  _ActiveEmergencyBanner(
                    alert: activeAlert,
                    onOpenMap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ExitRoutesScreen(
                            initialRoute: ExitRouteOption.primary,
                          ),
                        ),
                      );
                    },
                    onOpenChecklist: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EvacuationChecklistScreen(),
                        ),
                      );
                    },
                    onOpenInstructions: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FireSafetyScreen(),
                        ),
                      );
                    },
                    onIssueAllClear: () async {
                      await controller.issueAllClear(activeAlert.id);
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('All Clear issued locally.'),
                        ),
                      );
                    },
                  )
                else
                  _StandbyStatusBanner(
                    onTrigger: _confirmTriggerEmergency,
                  ),
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Alert Feed',
                  trailing: Text(
                    '${controller.unacknowledgedAlertsCount} unread',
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
                          selected: _selectedSeverity == null,
                          onSelected: (_) =>
                              setState(() => _selectedSeverity = null),
                        ),
                      ),
                      ...FireAlertSeverity.values.map(
                        (severity) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(severity.label),
                            selected: _selectedSeverity == severity,
                            onSelected: (_) =>
                                setState(() => _selectedSeverity = severity),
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
                            Icons.notifications_off_outlined,
                            size: 38,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No alerts in this category',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map(
                    (alert) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FireAlertCard(
                        alert: alert,
                        timestampLabel: _formatTimestamp(alert.issuedAt),
                        onAcknowledge: () =>
                            controller.acknowledgeAlert(alert.id),
                        onIssueAllClear: () =>
                            controller.issueAllClear(alert.id),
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
                          'Alerts in Office Exit are local offline records for awareness and drills. They do not connect to a building fire panel or summon emergency services.',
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

class _ActiveEmergencyBanner extends StatelessWidget {
  const _ActiveEmergencyBanner({
    required this.alert,
    required this.onOpenMap,
    required this.onOpenChecklist,
    required this.onOpenInstructions,
    required this.onIssueAllClear,
  });

  final FireAlert alert;
  final VoidCallback onOpenMap;
  final VoidCallback onOpenChecklist;
  final VoidCallback onOpenInstructions;
  final VoidCallback onIssueAllClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF991B1B), Color(0xFFDC2626)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(36),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      alert.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      alert.location,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Colors.white.withAlpha(225),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            alert.message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.tonalIcon(
                onPressed: onOpenMap,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF991B1B),
                  minimumSize: const Size(0, 38),
                ),
                icon: const Icon(Icons.map_outlined, size: 17),
                label: const Text('Exit Map'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenChecklist,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withAlpha(170)),
                  minimumSize: const Size(0, 38),
                ),
                icon: const Icon(Icons.checklist_rounded, size: 17),
                label: const Text('Checklist'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenInstructions,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withAlpha(170)),
                  minimumSize: const Size(0, 38),
                ),
                icon: const Icon(Icons.local_fire_department_rounded, size: 17),
                label: const Text('Fire Rules'),
              ),
              OutlinedButton.icon(
                key: const Key('issue_all_clear_button'),
                onPressed: onIssueAllClear,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withAlpha(170)),
                  minimumSize: const Size(0, 38),
                ),
                icon: const Icon(Icons.verified_rounded, size: 17),
                label: const Text('Issue All Clear'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StandbyStatusBanner extends StatelessWidget {
  const _StandbyStatusBanner({required this.onTrigger});

  final VoidCallback onTrigger;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(32),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'All Clear — No Active Fire Alarm',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Review scheduled drill notices or run a local alert simulation.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withAlpha(224),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            key: const Key('trigger_fire_alert_button'),
            onPressed: onTrigger,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF991B1B),
              minimumSize: const Size(0, 38),
            ),
            icon: const Icon(Icons.campaign_rounded, size: 17),
            label: const Text('Trigger / Simulate Fire Alert'),
          ),
        ],
      ),
    );
  }
}

class _FireAlertCard extends StatelessWidget {
  const _FireAlertCard({
    required this.alert,
    required this.timestampLabel,
    required this.onAcknowledge,
    required this.onIssueAllClear,
  });

  final FireAlert alert;
  final String timestampLabel;
  final VoidCallback onAcknowledge;
  final VoidCallback onIssueAllClear;

  Color _accentFor(FireAlertSeverity severity) {
    switch (severity) {
      case FireAlertSeverity.emergency:
        return AppTheme.alertCrimson;
      case FireAlertSeverity.warning:
        return AppTheme.warningAmber;
      case FireAlertSeverity.drill:
        return const Color(0xFF0284C7);
      case FireAlertSeverity.allClear:
        return AppTheme.safeGreen;
    }
  }

  IconData _iconFor(FireAlertSeverity severity) {
    switch (severity) {
      case FireAlertSeverity.emergency:
        return Icons.local_fire_department_rounded;
      case FireAlertSeverity.warning:
        return Icons.warning_amber_rounded;
      case FireAlertSeverity.drill:
        return Icons.notifications_active_outlined;
      case FireAlertSeverity.allClear:
        return Icons.check_circle_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = _accentFor(alert.severity);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: alert.isActive && alert.severity == FireAlertSeverity.emergency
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: accent.withAlpha(isDark ? 48 : 24),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              _iconFor(alert.severity),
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
                                  alert.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${alert.location} · $timestampLabel',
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
                              color: accent.withAlpha(isDark ? 48 : 22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              alert.severity.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        alert.message,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                      ),
                      if (!alert.isAcknowledged ||
                          (alert.isActive &&
                              alert.severity ==
                                  FireAlertSeverity.emergency)) ...<Widget>[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            if (!alert.isAcknowledged)
                              FilledButton.tonal(
                                onPressed: onAcknowledge,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                ),
                                child: const Text('Acknowledge'),
                              ),
                            if (alert.isActive &&
                                alert.severity == FireAlertSeverity.emergency)
                              OutlinedButton(
                                onPressed: onIssueAllClear,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                ),
                                child: const Text('Issue All Clear'),
                              ),
                          ],
                        ),
                      ],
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

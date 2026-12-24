import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'accessibility_support_screen.dart';
import 'assembly_points_screen.dart';
import 'emergency_announcements_screen.dart';
import 'emergency_contacts_screen.dart';
import 'emergency_history_screen.dart';
import 'emergency_reporting_screen.dart';
import 'employee_guidelines_screen.dart';
import 'evacuation_checklist_screen.dart';
import 'evacuation_prep_steps_screen.dart';
import 'evacuation_procedures_screen.dart';
import 'evacuation_progress_tracker_screen.dart';
import 'evacuation_status_screen.dart';
import 'exit_routes_screen.dart';
import 'fire_alerts_screen.dart';
import 'fire_safety_screen.dart';
import 'first_aid_screen.dart';
import 'guide_detail_screen.dart';
import 'safe_exit_map_screen.dart';
import 'safety_quiz_screen.dart';
import 'safety_training_screen.dart';
import 'settings_screen.dart';

enum _SystemPillar {
  all('All'),
  maps('Evacuation & Maps'),
  response('Response & Care'),
  training('Compliance & Training'),
  operations('Operations & Logs');

  const _SystemPillar(this.label);
  final String label;
}

class SafetyManagementScreen extends StatefulWidget {
  const SafetyManagementScreen({super.key});

  @override
  State<SafetyManagementScreen> createState() => _SafetyManagementScreenState();
}

class _SafetyManagementScreenState extends State<SafetyManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  _SystemPillar _selectedPillar = _SystemPillar.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _open(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  Future<void> _copyStatusReport() async {
    final report = AppScope.of(context).generateSafetyStatusReport();
    await Clipboard.setData(ClipboardData(text: report));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied Office Safety Status Report to clipboard.'),
      ),
    );
  }

  Future<void> _confirmResetAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset all local safety data?'),
        content: const Text(
          'This clears your saved office profile, checklists, reviewed guides, training progress, quiz score, incident reports, and history stored on this device.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.alertCrimson,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset All'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }
    await AppScope.of(context).resetAllLocalData();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local safety data reset.')),
    );
  }

  List<_SystemModule> _buildModules(AppController c) {
    return <_SystemModule>[
      // Evacuation & Maps
      _SystemModule(
        keyName: 'sys_mod_exit_routes',
        pillar: _SystemPillar.maps,
        title: 'Exit Routes Schematic',
        subtitle: 'Primary, alternate & refuge corridor paths',
        badge: 'Interactive',
        icon: Icons.alt_route_rounded,
        accent: AppTheme.seedPrimary,
        builder: () => const ExitRoutesScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_safe_map',
        pillar: _SystemPillar.maps,
        title: 'Multi-Floor Safe Exit Map',
        subtitle: 'Ground to Floor 4 with safety gear & hazards',
        badge: '4 Floors',
        icon: Icons.explore_outlined,
        accent: AppTheme.safeGreen,
        builder: () => const SafeExitMapScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_assembly',
        pillar: _SystemPillar.maps,
        title: 'Assembly Point Locations',
        subtitle: 'Campus muster Zones A–D & default selector',
        badge: '4 Zones',
        icon: Icons.groups_outlined,
        accent: AppTheme.safeGreen,
        builder: () => const AssemblyPointsScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_procedures',
        pillar: _SystemPillar.maps,
        title: 'Step-by-Step Procedures',
        subtitle: 'Guided stepper for Fire, Smoke, Quake & Outage',
        badge: '4 Plans',
        icon: Icons.format_list_numbered_rounded,
        accent: AppTheme.seedPrimary,
        builder: () => const EvacuationProceduresScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_prep_steps',
        pillar: _SystemPillar.maps,
        title: 'Evacuation Prep Roadmap',
        subtitle: '5-phase pre-alarm preparation (~15 min)',
        badge: '5 Phases',
        icon: Icons.stairs_rounded,
        accent: const Color(0xFF0284C7),
        builder: () => const EvacuationPrepStepsScreen(),
      ),

      // Response & Care
      _SystemModule(
        keyName: 'sys_mod_fire_safety',
        pillar: _SystemPillar.response,
        title: 'Fire Safety Instructions',
        subtitle: 'R.A.C.E., P.A.S.S., door checks & Classes A–K',
        badge: 'Critical',
        icon: Icons.local_fire_department_rounded,
        accent: AppTheme.alertCrimson,
        builder: () => const FireSafetyScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_fire_guide',
        pillar: _SystemPillar.response,
        title: 'Fire Evacuation Guide',
        subtitle: 'Ordered steps & Do / Don\'t safety rules',
        badge: c.isGuideReviewed('guide-fire') ? 'Reviewed' : 'Unread',
        icon: Icons.menu_book_rounded,
        accent: AppTheme.warningAmber,
        builder: () => const GuideDetailScreen(guideId: 'guide-fire'),
      ),
      _SystemModule(
        keyName: 'sys_mod_first_aid',
        pillar: _SystemPillar.response,
        title: 'First-Aid Safety Info',
        subtitle: 'DR. ABC survey, burns, choking & AED sites',
        badge: 'Care',
        icon: Icons.medical_services_rounded,
        accent: AppTheme.safeGreen,
        builder: () => const FirstAidScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_accessibility',
        pillar: _SystemPillar.response,
        title: 'Accessibility Support',
        subtitle: 'Mobility, vision, hearing, sensory & buddy PEEP',
        badge: 'Inclusive',
        icon: Icons.accessible_forward_rounded,
        accent: const Color(0xFF0284C7),
        builder: () => const AccessibilitySupportScreen(),
      ),

      // Compliance & Training
      _SystemModule(
        keyName: 'sys_mod_training',
        pillar: _SystemPillar.training,
        title: 'Safety Training Hub',
        subtitle: 'Short modules & inline knowledge checks',
        badge: '${c.completedTrainingCount}/${AppController.totalTrainingModules}',
        icon: Icons.school_rounded,
        accent: const Color(0xFF6366F1),
        builder: () => const SafetyTrainingScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_quiz',
        pillar: _SystemPillar.training,
        title: 'Safety Awareness Quiz',
        subtitle: '8-question scored assessment & answer review',
        badge: c.bestQuizScore == null ? 'New' : '${c.bestQuizScore}/8',
        icon: Icons.quiz_outlined,
        accent: AppTheme.warningAmber,
        builder: () => const SafetyQuizScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_guidelines',
        pillar: _SystemPillar.training,
        title: 'Employee Safety Guidelines',
        subtitle: 'Workplace policy handbook & acknowledgement',
        badge: c.hasAcknowledgedEmployeeGuidelines ? 'Signed' : 'Pending',
        icon: Icons.policy_outlined,
        accent: AppTheme.seedPrimary,
        builder: () => const EmployeeGuidelinesScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_evac_checklist',
        pillar: _SystemPillar.training,
        title: 'Live Evacuation Checklist',
        subtitle: '12 live exit steps with drill timer',
        badge: '${c.evacCompletedCount}/${AppController.totalEvacuationSteps}',
        icon: Icons.fact_check_outlined,
        accent: AppTheme.alertCrimson,
        builder: () => const EvacuationChecklistScreen(),
      ),

      // Operations & Logs
      _SystemModule(
        keyName: 'sys_mod_alerts',
        pillar: _SystemPillar.operations,
        title: 'Fire Emergency Alerts',
        subtitle: 'Live alarm simulation, warnings & all-clear',
        badge: c.hasActiveFireEmergency
            ? 'ACTIVE'
            : '${c.unacknowledgedAlertsCount} unread',
        icon: Icons.notifications_active_outlined,
        accent: AppTheme.alertCrimson,
        builder: () => const FireAlertsScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_announcements',
        pillar: _SystemPillar.operations,
        title: 'Announcement Panel',
        subtitle: 'Pinned safety broadcasts & read tracking',
        badge: '${c.unreadAnnouncementsCount} new',
        icon: Icons.campaign_rounded,
        accent: AppTheme.warningAmber,
        builder: () => const EmergencyAnnouncementsScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_status',
        pillar: _SystemPillar.operations,
        title: 'Employee Roll Call',
        subtitle: 'Track Safe, Evacuating & Needs Help headcount',
        badge: '${c.safeEmployeesCount}/${c.employeeStatuses.length} Safe',
        icon: Icons.groups_rounded,
        accent: AppTheme.safeGreen,
        builder: () => const EvacuationStatusScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_tracker',
        pillar: _SystemPillar.operations,
        title: 'Evacuation Progress Tracker',
        subtitle: '5 milestones, floor clearance & breakdown',
        badge: '${(c.overallEvacuationProgress * 100).round()}%',
        icon: Icons.track_changes_rounded,
        accent: AppTheme.seedPrimary,
        builder: () => const EvacuationProgressTrackerScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_reporting',
        pillar: _SystemPillar.operations,
        title: 'Emergency Reporting',
        subtitle: 'Log blocked exits, hazards & incidents offline',
        badge: '${c.openIncidentReportsCount} open',
        icon: Icons.report_gmailerrorred_rounded,
        accent: AppTheme.alertCrimson,
        builder: () => const EmergencyReportingScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_contacts',
        pillar: _SystemPillar.operations,
        title: 'Emergency Contacts',
        subtitle: 'Quick numbers 112/101/102/100 & directory',
        badge: '${c.contacts.length} saved',
        icon: Icons.phone_in_talk_outlined,
        accent: const Color(0xFF0284C7),
        builder: () => const EmergencyContactsScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_history',
        pillar: _SystemPillar.operations,
        title: 'Emergency History Record',
        subtitle: 'Drills, response times & incident log archive',
        badge: '${c.emergencyHistory.length} logs',
        icon: Icons.history_edu_rounded,
        accent: AppTheme.seedPrimary,
        builder: () => const EmergencyHistoryScreen(),
      ),
      _SystemModule(
        keyName: 'sys_mod_settings',
        pillar: _SystemPillar.operations,
        title: 'Office Profile & Settings',
        subtitle: 'Floor, exits, muster zone, warden & theme',
        badge: '${c.profileFieldsCompleted}/5',
        icon: Icons.settings_outlined,
        accent: const Color(0xFF64748B),
        builder: () => const SettingsScreen(),
      ),
    ];
  }

  List<String> _buildAttentionItems(AppController c) {
    final items = <String>[];
    if (c.hasActiveFireEmergency) {
      items.add('Active Fire Emergency Alert is turned on — verify All-Clear.');
    }
    if (c.needsHelpEmployeesCount > 0) {
      items.add(
        '${c.needsHelpEmployeesCount} employee(s) marked Needs Help in Roll Call.',
      );
    }
    if (c.openIncidentReportsCount > 0) {
      items.add(
        '${c.openIncidentReportsCount} open incident/hazard report(s) awaiting review.',
      );
    }
    if (c.profileFieldsCompleted < 5) {
      items.add(
        'Office Profile is ${c.profileFieldsCompleted}/5 complete — add missing exits/contacts.',
      );
    }
    if (!c.hasAcknowledgedEmployeeGuidelines) {
      items.add('Employee Safety Guidelines policy acknowledgement is pending.');
    }
    if (c.bestQuizScore == null) {
      items.add('Safety Awareness Quiz has not been completed yet.');
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final systemPct = (controller.overallSystemReadinessScore * 100).round();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final normalized = _query.trim().toLowerCase();

    final modules = _buildModules(controller).where((mod) {
      if (_selectedPillar != _SystemPillar.all &&
          mod.pillar != _selectedPillar) {
        return false;
      }
      if (normalized.isEmpty) {
        return true;
      }
      return mod.title.toLowerCase().contains(normalized) ||
          mod.subtitle.toLowerCase().contains(normalized) ||
          mod.pillar.label.toLowerCase().contains(normalized);
    }).toList(growable: false);

    final attentionItems = _buildAttentionItems(controller);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Management System'),
        actions: <Widget>[
          IconButton(
            key: const Key('export_safety_report_button'),
            tooltip: 'Copy status report',
            onPressed: _copyStatusReport,
            icon: const Icon(Icons.copy_all_rounded),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // System Readiness Hero Banner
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
                                  Color(0xFF0F766E),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: isDark
                            ? Border.all(
                                color: const Color(0xFF2DD4BF).withAlpha(55),
                              )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(28),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.admin_panel_settings_rounded,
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
                                      'Office Safety Command Center',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      '21 integrated offline modules · Unified readiness index',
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
                                '$systemPct%',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: controller.overallSystemReadinessScore,
                              minHeight: 7,
                              backgroundColor: Colors.white.withAlpha(46),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF5EEAD4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              FilledButton.tonalIcon(
                                onPressed: _copyStatusReport,
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.seedPrimary,
                                  minimumSize: const Size(0, 36),
                                ),
                                icon: const Icon(Icons.description_outlined, size: 16),
                                label: const Text('Copy Status Report'),
                              ),
                              OutlinedButton.icon(
                                onPressed: _confirmResetAllData,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(
                                    color: Colors.white.withAlpha(170),
                                  ),
                                  minimumSize: const Size(0, 36),
                                ),
                                icon: const Icon(Icons.restart_alt_rounded, size: 16),
                                label: const Text('Reset Data'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Live Operations KPI Grid
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        _KpiBox(
                          width: isWide ? 166 : (constraints.maxWidth - 42) / 2,
                          label: 'Alerts Unread',
                          value: '${controller.unacknowledgedAlertsCount}',
                          accent: controller.hasActiveFireEmergency
                              ? AppTheme.alertCrimson
                              : AppTheme.warningAmber,
                          onTap: () => _open(const FireAlertsScreen()),
                        ),
                        _KpiBox(
                          width: isWide ? 166 : (constraints.maxWidth - 42) / 2,
                          label: 'Open Reports',
                          value: '${controller.openIncidentReportsCount}',
                          accent: AppTheme.alertCrimson,
                          onTap: () => _open(const EmergencyReportingScreen()),
                        ),
                        _KpiBox(
                          width: isWide ? 166 : (constraints.maxWidth - 42) / 2,
                          label: 'Employees Safe',
                          value:
                              '${controller.safeEmployeesCount}/${controller.employeeStatuses.length}',
                          accent: AppTheme.safeGreen,
                          onTap: () => _open(const EvacuationStatusScreen()),
                        ),
                        _KpiBox(
                          width: isWide ? 166 : (constraints.maxWidth - 42) / 2,
                          label: 'Safety Checks',
                          value:
                              '${controller.checklistCompletedCount}/${controller.checklistItems.length}',
                          accent: AppTheme.seedPrimary,
                          onTap: () =>
                              _open(const EvacuationProgressTrackerScreen()),
                        ),
                        _KpiBox(
                          width: isWide ? 166 : (constraints.maxWidth - 42) / 2,
                          label: 'Training Done',
                          value:
                              '${controller.completedTrainingCount}/${AppController.totalTrainingModules}',
                          accent: const Color(0xFF6366F1),
                          onTap: () => _open(const SafetyTrainingScreen()),
                        ),
                        _KpiBox(
                          width: isWide ? 166 : (constraints.maxWidth - 42) / 2,
                          label: 'History Logs',
                          value: '${controller.emergencyHistory.length}',
                          accent: const Color(0xFF0284C7),
                          onTap: () => _open(const EmergencyHistoryScreen()),
                        ),
                      ],
                    ),
                    if (attentionItems.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 18),
                      const SectionHeader(title: 'Attention & Compliance Items'),
                      const SizedBox(height: 8),
                      Card(
                        color: AppTheme.warningAmber.withAlpha(isDark ? 32 : 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: AppTheme.warningAmber
                                .withAlpha(isDark ? 95 : 55),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: attentionItems
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 3,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Icon(
                                          Icons.error_outline_rounded,
                                          size: 16,
                                          color: isDark
                                              ? const Color(0xFFFCD34D)
                                              : const Color(0xFFB45309),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            item,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(height: 1.35),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SectionHeader(
                      title: 'All Safety Modules',
                      trailing: Text(
                        '${modules.length} shown',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      key: const Key('sys_modules_search_field'),
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText:
                            'Search modules (e.g. map, quiz, fire, roll call)',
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
                        children: _SystemPillar.values.map((pillar) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              key: Key('sys_pillar_${pillar.name}'),
                              label: Text(pillar.label),
                              selected: _selectedPillar == pillar,
                              onSelected: (_) {
                                setState(() => _selectedPillar = pillar);
                              },
                            ),
                          );
                        }).toList(growable: false),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (modules.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'No modules match "$_query".',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ),
                      )
                    else if (isWide)
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: modules.map((mod) {
                          final usable = constraints.maxWidth > 1080
                              ? 1048.0
                              : constraints.maxWidth - 32;
                          return SizedBox(
                            width: (usable - 12) / 2,
                            child: _SystemModuleCard(
                              module: mod,
                              onTap: () => _open(mod.builder()),
                            ),
                          );
                        }).toList(growable: false),
                      )
                    else
                      Column(
                        children: modules
                            .map(
                              (mod) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _SystemModuleCard(
                                  module: mod,
                                  onTap: () => _open(mod.builder()),
                                ),
                              ),
                            )
                            .toList(growable: false),
                      ),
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

class _KpiBox extends StatelessWidget {
  const _KpiBox({
    required this.width,
    required this.label,
    required this.value,
    required this.accent,
    required this.onTap,
  });

  final double width;
  final String label;
  final String value;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return SizedBox(
      width: width < 120 ? 120 : width,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withAlpha(isDark ? 95 : 55)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
        ),
      ),
    );
  }
}

class _SystemModuleCard extends StatelessWidget {
  const _SystemModuleCard({
    required this.module,
    required this.onTap,
  });

  final _SystemModule module;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return Card(
      child: InkWell(
        key: Key(module.keyName),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: module.accent.withAlpha(isDark ? 52 : 24),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(module.icon, color: module.accent, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      module.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      module.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: module.accent.withAlpha(isDark ? 44 : 20),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  module.badge,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: module.accent,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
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

class _SystemModule {
  const _SystemModule({
    required this.keyName,
    required this.pillar,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.accent,
    required this.builder,
  });

  final String keyName;
  final _SystemPillar pillar;
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color accent;
  final Widget Function() builder;
}

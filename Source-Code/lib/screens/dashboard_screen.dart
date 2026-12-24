import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/checklist_item.dart';
import '../models/emergency_announcement.dart';
import '../models/emergency_contact.dart';
import '../models/fire_alert.dart';
import '../models/office_profile.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/dashboard_metric_card.dart';
import '../widgets/decision_record_tile.dart';
import '../widgets/priority_badge.dart';
import '../widgets/readiness_ring_card.dart';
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
import 'safety_management_screen.dart';
import 'safety_quiz_screen.dart';
import 'safety_training_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onSelectTab});

  final ValueChanged<int>? onSelectTab;

  static const List<_PriorityStep> _topPriorities = <_PriorityStep>[
    _PriorityStep(
      rank: '01',
      icon: Icons.alt_route_rounded,
      title: 'Know two clear exit routes',
      detail:
          'Locate both your primary and alternate stairwell before an alarm sounds.',
      priority: SafetyPriority.critical,
    ),
    _PriorityStep(
      rank: '02',
      icon: Icons.elevator_outlined,
      title: 'Never use elevators in an alarm',
      detail:
          'Smoke, heat, and power loss can trap occupants inside elevator shafts.',
      priority: SafetyPriority.critical,
    ),
    _PriorityStep(
      rank: '03',
      icon: Icons.groups_rounded,
      title: 'Check in at the assembly point',
      detail:
          'Report directly to your floor warden so responders know everyone is out.',
      priority: SafetyPriority.high,
    ),
  ];

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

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
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final completedFields = controller.profileFieldsCompleted;
    final recordCount = controller.decisions.length;
    final activeEmergency = controller.activeEmergencyAlert;
    final unreadAlerts = controller.unacknowledgedAlertsCount;

    void openAlerts() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const FireAlertsScreen()),
      );
    }

    final alertBanner = activeEmergency != null
        ? _DashboardEmergencyAlertBanner(
            alert: activeEmergency,
            onOpenAlerts: openAlerts,
            onOpenMap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ExitRoutesScreen(
                    initialRoute: ExitRouteOption.primary,
                  ),
                ),
              );
            },
          )
        : (unreadAlerts > 0
            ? _DashboardAlertsSummaryStrip(
                unreadCount: unreadAlerts,
                latestTitle: controller.fireAlerts
                    .firstWhere((alert) => !alert.isAcknowledged)
                    .title,
                onTap: openAlerts,
              )
            : null);

    final quickJumpStrip = _MobileQuickJumpStrip(
      unreadAlerts: unreadAlerts,
      hasEmergency: activeEmergency != null,
      onMap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ExitRoutesScreen()),
        );
      },
      onAlerts: openAlerts,
      onChecklist: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EvacuationChecklistScreen(),
          ),
        );
      },
      onContacts: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EmergencyContactsScreen(),
          ),
        );
      },
      onReport: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EmergencyReportingScreen(),
          ),
        );
      },
      onFirstAid: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const FirstAidScreen()),
        );
      },
    );

    final heroCard = ReadinessRingCard(
      score: controller.readinessScore,
      subtitle: completedFields == 5
          ? 'Your core office exit details are saved offline and ready.'
          : 'Add your exits and assembly point to strengthen readiness.',
      profileStatusLabel: 'Profile $completedFields/5',
      completedLabel: '$recordCount ${recordCount == 1 ? 'record' : 'records'}',
      completedSegments: completedFields,
      totalSegments: 5,
      actionLabel: completedFields == 5 ? 'Review' : 'Complete',
      onActionTap: () => _openSettings(context),
    );

    final routeCard = _OfficeRouteCard(
      profile: profile,
      onConfigure: () => _openSettings(context),
      onViewMap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ExitRoutesScreen()),
        );
      },
      onOpenSafeMap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SafeExitMapScreen()),
        );
      },
      onOpenAssemblyPoints: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AssemblyPointsScreen(),
          ),
        );
      },
    );

    final totalGuides = controller.responseGuides.length;
    final reviewedGuides = controller.reviewedGuidesCount;
    final evacuationGuideBanner = _EvacuationGuideBanner(
      reviewedCount: reviewedGuides,
      totalGuides: totalGuides,
      onOpenFireGuide: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const GuideDetailScreen(guideId: 'guide-fire'),
          ),
        );
      },
      onOpenFireSafety: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FireSafetyScreen(),
          ),
        );
      },
      onOpenPrepSteps: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EvacuationPrepStepsScreen(),
          ),
        );
      },
      onOpenEvacChecklist: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EvacuationChecklistScreen(),
          ),
        );
      },
      onOpenProcedures: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EvacuationProceduresScreen(),
          ),
        );
      },
      onBrowseAll: () => onSelectTab?.call(2),
    );

    final announcementPanel = _DashboardAnnouncementPanel(
      announcement: controller.featuredAnnouncement,
      unreadCount: controller.unreadAnnouncementsCount,
      onOpenPanel: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EmergencyAnnouncementsScreen(),
          ),
        );
      },
      onMarkRead: (id) => controller.markAnnouncementRead(id),
    );

    final progressTrackerCard = Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppTheme.seedPrimary.withAlpha(isDark ? 38 : 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: AppTheme.seedPrimary.withAlpha(isDark ? 105 : 65),
        ),
      ),
      child: InkWell(
        key: const Key('open_progress_tracker_card'),
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const EvacuationProgressTrackerScreen(),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.seedPrimary.withAlpha(isDark ? 56 : 26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.track_changes_rounded,
                  size: 20,
                  color: isDark
                      ? const Color(0xFF5EEAD4)
                      : AppTheme.seedPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Evacuation Progress Tracker',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${(controller.overallEvacuationProgress * 100).round()}% overall · ${controller.completedEvacMilestonesCount}/5 phases verified',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );

    final employeeStatusCard = _EmployeeEvacuationStatusCard(
      safeCount: controller.safeEmployeesCount,
      evacuatingCount: controller.evacuatingEmployeesCount,
      needsHelpCount: controller.needsHelpEmployeesCount,
      totalCount: controller.employeeStatuses.length,
      onOpen: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EvacuationStatusScreen(),
          ),
        );
      },
    );

    final emergencyContactsSection = _EmergencyContactsSection(
      emergencyNumber: profile.emergencyNumber.trim(),
      floorWarden: profile.floorWarden.trim(),
      contacts: controller.contacts,
      onCopy: (number) => _copyEmergencyNumber(context, number),
      onManage: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const EmergencyContactsScreen(),
          ),
        );
      },
      onEditProfile: () => _openSettings(context),
    );

    final metricsSection = _MetricsGrid(
      completedFields: completedFields,
      recordCount: recordCount,
      criticalCount: _topPriorities
          .where((step) => step.priority == SafetyPriority.critical)
          .length,
      onTapProfile: () => _openSettings(context),
      onTapRecords: () => onSelectTab?.call(3),
      onTapGuides: () => onSelectTab?.call(2),
    );

    final checklistDone = controller.checklistCompletedCount;
    final checklistTotal = controller.checklistItems.length;
    final quickActionsSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Quick Actions'),
        const SizedBox(height: 12),
        _QuickActionsGrid(
          prepareSubtitle: '$checklistDone/$checklistTotal safety checks',
          onPrepare: () => onSelectTab?.call(1),
          onRespond: () => onSelectTab?.call(2),
          onDecisions: () => onSelectTab?.call(3),
          onProfile: () => _openSettings(context),
        ),
        const SizedBox(height: 10),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: AppTheme.alertCrimson.withAlpha(isDark ? 34 : 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: AppTheme.alertCrimson.withAlpha(isDark ? 95 : 55),
            ),
          ),
          child: InkWell(
            key: const Key('open_reporting_card'),
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EmergencyReportingScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.alertCrimson.withAlpha(isDark ? 56 : 26),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.report_gmailerrorred_rounded,
                      color: isDark
                          ? const Color(0xFFFCA5A5)
                          : AppTheme.alertCrimson,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Emergency Reporting System',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          controller.openIncidentReportsCount == 0
                              ? 'Log blocked exits, hazards, or incidents offline'
                              : '${controller.openIncidentReportsCount} open report${controller.openIncidentReportsCount == 1 ? '' : 's'} · Tap to manage',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    final prioritiesSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Top Safety Priorities'),
        const SizedBox(height: 12),
        ..._topPriorities.map(
          (step) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _PriorityStepCard(step: step),
          ),
        ),
        const SizedBox(height: 6),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: AppTheme.seedPrimary.withAlpha(isDark ? 105 : 70),
            ),
          ),
          child: InkWell(
            key: const Key('open_guidelines_card'),
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EmployeeGuidelinesScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.seedPrimary.withAlpha(isDark ? 52 : 24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.policy_outlined,
                      size: 20,
                      color: isDark
                          ? const Color(0xFF5EEAD4)
                          : AppTheme.seedPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Employee Safety Guidelines',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          controller.hasAcknowledgedEmployeeGuidelines
                              ? 'Acknowledged · Tap to review workplace policies'
                              : 'Review everyday safety & evacuation policies',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: AppTheme.safeGreen.withAlpha(isDark ? 34 : 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: AppTheme.safeGreen.withAlpha(isDark ? 95 : 55),
            ),
          ),
          child: InkWell(
            key: const Key('open_first_aid_dashboard_card'),
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FirstAidScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.safeGreen.withAlpha(isDark ? 56 : 26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.medical_services_rounded,
                      size: 20,
                      color: isDark
                          ? const Color(0xFF86EFAC)
                          : AppTheme.safeGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'First-Aid Safety Information',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'DR. ABC steps, burns, choking, and AED kit locations',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: const Color(0xFF6366F1).withAlpha(isDark ? 38 : 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: const Color(0xFF6366F1).withAlpha(isDark ? 105 : 65),
            ),
          ),
          child: InkWell(
            key: const Key('open_safety_training_card'),
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SafetyTrainingScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1)
                          .withAlpha(isDark ? 60 : 26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      size: 20,
                      color: Color(0xFF6366F1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Safety Training Section',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${controller.completedTrainingCount}/5 modules completed · Interactive quizzes',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('open_safety_quiz_button'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SafetyQuizScreen(),
                        ),
                      );
                    },
                    child: Text(
                      controller.bestQuizScore == null
                          ? 'Quiz'
                          : 'Quiz (${controller.bestQuizScore}/8)',
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: const Color(0xFF0284C7).withAlpha(isDark ? 36 : 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: const Color(0xFF0284C7).withAlpha(isDark ? 105 : 65),
            ),
          ),
          child: InkWell(
            key: const Key('open_accessibility_support_card'),
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AccessibilitySupportScreen(),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0284C7)
                          .withAlpha(isDark ? 56 : 24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.accessible_forward_rounded,
                      size: 20,
                      color: Color(0xFF0284C7),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Accessibility Support',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Mobility, vision, hearing, sensory & buddy guidance',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    final recentActivitySection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Recent Activity',
          trailing: TextButton(
            onPressed: () => onSelectTab?.call(3),
            child: const Text('View all'),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: AppTheme.seedPrimary.withAlpha(isDark ? 105 : 65),
            ),
          ),
          child: ListTile(
            key: const Key('open_emergency_history_dashboard_card'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const EmergencyHistoryScreen(),
                ),
              );
            },
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.seedPrimary.withAlpha(isDark ? 52 : 24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.history_edu_rounded,
                size: 20,
                color: isDark
                    ? const Color(0xFF5EEAD4)
                    : AppTheme.seedPrimary,
              ),
            ),
            title: Text(
              'Emergency History Record',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            subtitle: Text(
              '${controller.emergencyHistory.length} events logged · ${controller.historyDrillsCount} drill${controller.historyDrillsCount == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
        const SizedBox(height: 10),
        if (controller.decisions.isEmpty)
          _EmptyActivityCard(
            onOpenGuides: () => onSelectTab?.call(2),
            onOpenScenarios: () => onSelectTab?.call(3),
          )
        else
          ...controller.decisions.take(3).map(
                (record) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: DecisionRecordTile.fromRecord(record),
                ),
              ),
      ],
    );

    final footerNotice = _DisclaimerFooter();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 16,
        title: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[AppTheme.seedPrimary, Color(0xFF14B8A6)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.exit_to_app_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Office Exit',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          height: 1.1,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppTheme.safeGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Offline evacuation hub',
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          _HeaderIconButton(
            key: const Key('open_safety_management_button'),
            tooltip: 'Safety Management System',
            icon: Icons.grid_view_rounded,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SafetyManagementScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          _AlertsBellButton(
            unreadCount: unreadAlerts,
            hasEmergency: activeEmergency != null,
            onPressed: openAlerts,
          ),
          const SizedBox(width: 8),
          _HeaderIconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            onPressed: () {
              controller.updateThemeMode(
                isDark ? ThemeMode.light : ThemeMode.dark,
              );
            },
          ),
          const SizedBox(width: 8),
          _HeaderIconButton(
            key: const Key('open_settings_button'),
            tooltip: 'Office Profile & Settings',
            icon: Icons.settings_outlined,
            onPressed: () => _openSettings(context),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;

          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              isWide ? 24 : 16,
              8,
              isWide ? 24 : 16,
              28,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: isWide
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (alertBanner != null) ...<Widget>[
                            alertBanner,
                            const SizedBox(height: 16),
                          ],
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                flex: 7,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    heroCard,
                                    const SizedBox(height: 14),
                                    quickJumpStrip,
                                    const SizedBox(height: 16),
                                    announcementPanel,
                                    const SizedBox(height: 16),
                                    evacuationGuideBanner,
                                    const SizedBox(height: 16),
                                    routeCard,
                                    const SizedBox(height: 24),
                                    quickActionsSection,
                                    const SizedBox(height: 24),
                                    recentActivitySection,
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    metricsSection,
                                    const SizedBox(height: 18),
                                    emergencyContactsSection,
                                    const SizedBox(height: 16),
                                    employeeStatusCard,
                                    const SizedBox(height: 12),
                                    progressTrackerCard,
                                    const SizedBox(height: 24),
                                    prioritiesSection,
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          footerNotice,
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (alertBanner != null) ...<Widget>[
                            alertBanner,
                            const SizedBox(height: 14),
                          ],
                          heroCard,
                          const SizedBox(height: 14),
                          quickJumpStrip,
                          const SizedBox(height: 16),
                          announcementPanel,
                          const SizedBox(height: 16),
                          evacuationGuideBanner,
                          const SizedBox(height: 16),
                          metricsSection,
                          const SizedBox(height: 16),
                          routeCard,
                          const SizedBox(height: 18),
                          emergencyContactsSection,
                          const SizedBox(height: 16),
                          employeeStatusCard,
                          const SizedBox(height: 12),
                          progressTrackerCard,
                          const SizedBox(height: 24),
                          quickActionsSection,
                          const SizedBox(height: 24),
                          prioritiesSection,
                          const SizedBox(height: 18),
                          recentActivitySection,
                          const SizedBox(height: 18),
                          footerNotice,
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

class _MobileQuickJumpStrip extends StatelessWidget {
  const _MobileQuickJumpStrip({
    required this.unreadAlerts,
    required this.hasEmergency,
    required this.onMap,
    required this.onAlerts,
    required this.onChecklist,
    required this.onContacts,
    required this.onReport,
    required this.onFirstAid,
  });

  final int unreadAlerts;
  final bool hasEmergency;
  final VoidCallback onMap;
  final VoidCallback onAlerts;
  final VoidCallback onChecklist;
  final VoidCallback onContacts;
  final VoidCallback onReport;
  final VoidCallback onFirstAid;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          _JumpPill(
            key: const Key('mobile_jump_map'),
            icon: Icons.map_outlined,
            label: 'Exit Map',
            accent: AppTheme.seedPrimary,
            onTap: onMap,
          ),
          const SizedBox(width: 8),
          _JumpPill(
            key: const Key('mobile_jump_alerts'),
            icon: hasEmergency
                ? Icons.notifications_active_rounded
                : Icons.notifications_outlined,
            label: unreadAlerts > 0 ? 'Alerts ($unreadAlerts)' : 'Alerts',
            accent: hasEmergency ? AppTheme.alertCrimson : AppTheme.warningAmber,
            onTap: onAlerts,
          ),
          const SizedBox(width: 8),
          _JumpPill(
            key: const Key('mobile_jump_checklist'),
            icon: Icons.fact_check_outlined,
            label: 'Evac Check',
            accent: const Color(0xFF0284C7),
            onTap: onChecklist,
          ),
          const SizedBox(width: 8),
          _JumpPill(
            key: const Key('mobile_jump_contacts'),
            icon: Icons.phone_in_talk_outlined,
            label: 'Contacts',
            accent: AppTheme.alertCrimson,
            onTap: onContacts,
          ),
          const SizedBox(width: 8),
          _JumpPill(
            key: const Key('mobile_jump_report'),
            icon: Icons.report_gmailerrorred_rounded,
            label: 'Report',
            accent: const Color(0xFFEA580C),
            onTap: onReport,
          ),
          const SizedBox(width: 8),
          _JumpPill(
            key: const Key('mobile_jump_first_aid'),
            icon: Icons.medical_services_outlined,
            label: 'First Aid',
            accent: AppTheme.safeGreen,
            onTap: onFirstAid,
          ),
        ],
      ),
    );
  }
}

class _JumpPill extends StatelessWidget {
  const _JumpPill({
    super.key,
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return Material(
      color: scheme.surface,
      shape: StadiumBorder(
        side: BorderSide(color: accent.withAlpha(isDark ? 105 : 70)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 17, color: accent),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertsBellButton extends StatelessWidget {
  const _AlertsBellButton({
    required this.unreadCount,
    required this.hasEmergency,
    required this.onPressed,
  });

  final int unreadCount;
  final bool hasEmergency;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final badgeColor =
        hasEmergency ? AppTheme.alertCrimson : AppTheme.warningAmber;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        IconButton(
          key: const Key('open_alerts_button'),
          tooltip: 'Fire Emergency Alerts',
          onPressed: onPressed,
          style: IconButton.styleFrom(
            backgroundColor: hasEmergency
                ? AppTheme.alertCrimson.withAlpha(isDark ? 65 : 28)
                : scheme.surface,
            side: BorderSide(
              color: hasEmergency
                  ? AppTheme.alertCrimson
                  : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
            ),
            minimumSize: const Size(40, 40),
          ),
          icon: Icon(
            hasEmergency
                ? Icons.notifications_active_rounded
                : Icons.notifications_outlined,
            size: 20,
            color: hasEmergency
                ? (isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson)
                : null,
          ),
        ),
        if (unreadCount > 0)
          Positioned(
            right: -2,
            top: -2,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: scheme.surface, width: 1.5),
                ),
                child: Text(
                  unreadCount > 9 ? '9+' : '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DashboardEmergencyAlertBanner extends StatelessWidget {
  const _DashboardEmergencyAlertBanner({
    required this.alert,
    required this.onOpenAlerts,
    required this.onOpenMap,
  });

  final FireAlert alert;
  final VoidCallback onOpenAlerts;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF991B1B), Color(0xFFDC2626)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      alert.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      alert.location,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white.withAlpha(224),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              FilledButton.tonalIcon(
                onPressed: onOpenMap,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF991B1B),
                  minimumSize: const Size(0, 34),
                ),
                icon: const Icon(Icons.map_outlined, size: 15),
                label: const Text('Exit Map'),
              ),
              OutlinedButton(
                onPressed: onOpenAlerts,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withAlpha(170)),
                  minimumSize: const Size(0, 34),
                ),
                child: const Text('Manage Alert'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmployeeEvacuationStatusCard extends StatelessWidget {
  const _EmployeeEvacuationStatusCard({
    required this.safeCount,
    required this.evacuatingCount,
    required this.needsHelpCount,
    required this.totalCount,
    required this.onOpen,
  });

  final int safeCount;
  final int evacuatingCount;
  final int needsHelpCount;
  final int totalCount;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final progress = totalCount == 0 ? 0.0 : safeCount / totalCount;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: needsHelpCount > 0
              ? AppTheme.alertCrimson.withAlpha(isDark ? 120 : 85)
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: InkWell(
        key: const Key('open_employee_status_card'),
        borderRadius: BorderRadius.circular(18),
        onTap: onOpen,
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
                      color: AppTheme.seedPrimary.withAlpha(isDark ? 52 : 24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.groups_rounded,
                      color: isDark
                          ? const Color(0xFF5EEAD4)
                          : AppTheme.seedPrimary,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Employee Evacuation Status',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '$safeCount/$totalCount Safe · Tap to open roll call',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: scheme.surfaceContainerHighest,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.safeGreen,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  _MiniStatusBadge(
                    label: '$safeCount Safe',
                    color: AppTheme.safeGreen,
                  ),
                  _MiniStatusBadge(
                    label: '$evacuatingCount Evacuating',
                    color: AppTheme.warningAmber,
                  ),
                  _MiniStatusBadge(
                    label: '$needsHelpCount Needs Help',
                    color: AppTheme.alertCrimson,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStatusBadge extends StatelessWidget {
  const _MiniStatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 48 : 22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 10.5,
            ),
      ),
    );
  }
}

class _DashboardAnnouncementPanel extends StatelessWidget {
  const _DashboardAnnouncementPanel({
    required this.announcement,
    required this.unreadCount,
    required this.onOpenPanel,
    required this.onMarkRead,
  });

  final EmergencyAnnouncement? announcement;
  final int unreadCount;
  final VoidCallback onOpenPanel;
  final ValueChanged<String> onMarkRead;

  Color _accentFor(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return AppTheme.alertCrimson;
      case AnnouncementPriority.advisory:
        return AppTheme.warningAmber;
      case AnnouncementPriority.allClear:
        return AppTheme.safeGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final item = announcement;
    final accent =
        item == null ? AppTheme.seedPrimary : _accentFor(item.priority);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: item != null && item.priority == AnnouncementPriority.urgent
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
                          Icon(
                            Icons.campaign_rounded,
                            size: 19,
                            color: accent,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              'Emergency Announcement Panel',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          if (unreadCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withAlpha(isDark ? 52 : 24),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '$unreadCount new',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: accent,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (item == null)
                        Text(
                          'No announcements posted right now.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        )
                      else ...<Widget>[
                        Text(
                          item.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          FilledButton.tonalIcon(
                            key: const Key('open_announcements_button'),
                            onPressed: onOpenPanel,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            icon: const Icon(Icons.forum_outlined, size: 15),
                            label: const Text('Open Panel'),
                          ),
                          if (item != null && !item.isRead)
                            TextButton(
                              onPressed: () => onMarkRead(item.id),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 34),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                              ),
                              child: const Text('Mark Read'),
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

class _DashboardAlertsSummaryStrip extends StatelessWidget {
  const _DashboardAlertsSummaryStrip({
    required this.unreadCount,
    required this.latestTitle,
    required this.onTap,
  });

  final int unreadCount;
  final String latestTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppTheme.warningAmber.withAlpha(isDark ? 34 : 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: AppTheme.warningAmber.withAlpha(isDark ? 95 : 55),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: <Widget>[
              Icon(Icons.notifications_active_outlined, size: 19, color: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '$unreadCount safety alert${unreadCount == 1 ? '' : 's'}: $latestTitle',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 19),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: scheme.surface,
        side: BorderSide(
          color: scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
        minimumSize: const Size(40, 40),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.completedFields,
    required this.recordCount,
    required this.criticalCount,
    required this.onTapProfile,
    required this.onTapRecords,
    required this.onTapGuides,
  });

  final int completedFields;
  final int recordCount;
  final int criticalCount;
  final VoidCallback onTapProfile;
  final VoidCallback onTapRecords;
  final VoidCallback onTapGuides;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: DashboardMetricCard(
                icon: Icons.badge_outlined,
                value: '$completedFields/5',
                label: 'Profile Details',
                caption: completedFields == 5 ? 'Done' : 'Setup',
                accentColor: AppTheme.seedPrimary,
                onTap: onTapProfile,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DashboardMetricCard(
                icon: Icons.history_edu_rounded,
                value: '$recordCount',
                label: 'Saved Records',
                caption: 'Local',
                accentColor: const Color(0xFF0284C7),
                onTap: onTapRecords,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: DashboardMetricCard(
                icon: Icons.warning_amber_rounded,
                value: '$criticalCount',
                label: 'Critical Rules',
                caption: 'Focus',
                accentColor: AppTheme.warningAmber,
                onTap: onTapGuides,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: DashboardMetricCard(
                icon: Icons.cloud_done_outlined,
                value: '100%',
                label: 'Offline Access',
                caption: 'Ready',
                accentColor: AppTheme.safeGreen,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OfficeRouteCard extends StatelessWidget {
  const _OfficeRouteCard({
    required this.profile,
    required this.onConfigure,
    required this.onViewMap,
    required this.onOpenSafeMap,
    required this.onOpenAssemblyPoints,
  });

  final OfficeProfile profile;
  final VoidCallback onConfigure;
  final VoidCallback onViewMap;
  final VoidCallback onOpenSafeMap;
  final VoidCallback onOpenAssemblyPoints;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final hasDetails = profile.hasExitDetails;
    final floor = profile.floor.trim();
    final zone = profile.zone.trim();
    final primaryExit = profile.primaryExit.trim();
    final alternateExit = profile.alternateExit.trim();
    final assemblyPoint = profile.assemblyPoint.trim();

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: hasDetails
              ? AppTheme.seedPrimary.withAlpha(isDark ? 110 : 75)
              : scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onConfigure,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: hasDetails
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppTheme.seedPrimary
                                .withAlpha(isDark ? 56 : 24),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.location_on_rounded,
                            color: isDark
                                ? const Color(0xFF5EEAD4)
                                : AppTheme.seedPrimary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                floor.isEmpty
                                    ? 'Your Saved Exit Plan'
                                    : 'Floor: $floor',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                zone.isNotEmpty
                                    ? zone
                                    : 'Tap to update your evacuation route',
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
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.safeGreen
                                .withAlpha(isDark ? 48 : 24),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Saved',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isDark
                                      ? const Color(0xFF86EFAC)
                                      : AppTheme.safeGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0B1220)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: scheme.outlineVariant
                              .withAlpha(isDark ? 90 : 140),
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          if (primaryExit.isNotEmpty)
                            _RouteStopRow(
                              icon: Icons.exit_to_app_rounded,
                              accent: AppTheme.seedPrimary,
                              label: 'Exit: $primaryExit',
                              showConnector:
                                  alternateExit.isNotEmpty ||
                                      assemblyPoint.isNotEmpty,
                            ),
                          if (alternateExit.isNotEmpty)
                            _RouteStopRow(
                              icon: Icons.alt_route_rounded,
                              accent: AppTheme.warningAmber,
                              label: 'Alternate: $alternateExit',
                              showConnector: assemblyPoint.isNotEmpty,
                            ),
                          if (assemblyPoint.isNotEmpty)
                            _RouteStopRow(
                              icon: Icons.groups_rounded,
                              accent: AppTheme.safeGreen,
                              label: 'Assembly: $assemblyPoint',
                              showConnector: false,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.end,
                        children: <Widget>[
                          OutlinedButton.icon(
                            onPressed: onOpenAssemblyPoints,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.groups_outlined, size: 17),
                            label: const Text('Assembly Points'),
                          ),
                          OutlinedButton.icon(
                            onPressed: onOpenSafeMap,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.explore_outlined, size: 17),
                            label: const Text('Safe Exit Map'),
                          ),
                          FilledButton.tonalIcon(
                            key: const Key('view_exit_map_button'),
                            onPressed: onViewMap,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.map_outlined, size: 17),
                            label: const Text('View Exit Route Map'),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.seedPrimary
                                .withAlpha(isDark ? 56 : 24),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.add_location_alt_outlined,
                            color: isDark
                                ? const Color(0xFF5EEAD4)
                                : AppTheme.seedPrimary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Set your office exit plan',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Save your floor, nearest exits, and assembly point offline.',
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
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _MissingPill(
                          label: 'Floor',
                          isDone: floor.isNotEmpty,
                        ),
                        _MissingPill(
                          label: 'Primary Exit',
                          isDone: primaryExit.isNotEmpty,
                        ),
                        _MissingPill(
                          label: 'Assembly Point',
                          isDone: assemblyPoint.isNotEmpty,
                        ),
                        _MissingPill(
                          label: 'Emergency #',
                          isDone: profile.emergencyNumber.trim().isNotEmpty,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.end,
                        children: <Widget>[
                          OutlinedButton.icon(
                            key: const Key('open_assembly_points_button'),
                            onPressed: onOpenAssemblyPoints,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const Icon(Icons.groups_outlined, size: 16),
                            label: const Text('Assembly Points'),
                          ),
                          OutlinedButton.icon(
                            key: const Key('open_safe_exit_map_button'),
                            onPressed: onOpenSafeMap,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const Icon(Icons.explore_outlined, size: 16),
                            label: const Text('Safe Exit Map'),
                          ),
                          TextButton.icon(
                            key: const Key('view_exit_map_button'),
                            onPressed: onViewMap,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            icon: const Icon(Icons.map_outlined, size: 17),
                            label: const Text('Preview Exit Map'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _RouteStopRow extends StatelessWidget {
  const _RouteStopRow({
    required this.icon,
    required this.accent,
    required this.label,
    required this.showConnector,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Column(
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: accent.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15, color: accent),
            ),
            if (showConnector)
              Container(
                width: 2,
                height: 18,
                margin: const EdgeInsets.symmetric(vertical: 2),
                color: scheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MissingPill extends StatelessWidget {
  const _MissingPill({required this.label, required this.isDone});

  final String label;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final fg = isDone
        ? (isDark ? const Color(0xFF86EFAC) : AppTheme.safeGreen)
        : scheme.onSurfaceVariant;
    final bg = isDone
        ? AppTheme.safeGreen.withAlpha(isDark ? 44 : 22)
        : scheme.surfaceContainerHighest;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            isDone ? Icons.check_circle_rounded : Icons.add_circle_outline,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyContactsSection extends StatelessWidget {
  const _EmergencyContactsSection({
    required this.emergencyNumber,
    required this.floorWarden,
    required this.contacts,
    required this.onCopy,
    required this.onManage,
    required this.onEditProfile,
  });

  final String emergencyNumber;
  final String floorWarden;
  final List<EmergencyContact> contacts;
  final ValueChanged<String> onCopy;
  final VoidCallback onManage;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(
          title: 'Emergency Contacts',
          trailing: TextButton(
            key: const Key('manage_contacts_button'),
            onPressed: onManage,
            child: const Text('Manage'),
          ),
        ),
        const SizedBox(height: 8),
        if (emergencyNumber.isNotEmpty)
          _EmergencyContactCard(
            emergencyNumber: emergencyNumber,
            floorWarden: floorWarden,
            onCopy: () => onCopy(emergencyNumber),
          )
        else
          Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onEditProfile,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.alertCrimson
                            .withAlpha(isDark ? 48 : 22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.phone_in_talk_rounded,
                        color: isDark
                            ? const Color(0xFFFCA5A5)
                            : AppTheme.alertCrimson,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Primary Emergency Line',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            floorWarden.isNotEmpty
                                ? 'Warden: $floorWarden · Tap to set number'
                                : 'Add your local security desk or emergency number.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          ),
        if (contacts.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          ...contacts.take(3).map(
                (contact) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    color: scheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: scheme.outlineVariant
                            .withAlpha(isDark ? 120 : 180),
                      ),
                    ),
                    child: ListTile(
                      dense: true,
                      onTap: onManage,
                      leading: CircleAvatar(
                        radius: 17,
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(
                          Icons.contact_phone_outlined,
                          size: 17,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      title: Text(
                        contact.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      subtitle: Text(
                        '${contact.category.label} · ${contact.phone}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Copy number',
                        icon: const Icon(Icons.copy_rounded, size: 17),
                        onPressed: () => onCopy(contact.phone),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ],
    );
  }
}

class _EmergencyContactCard extends StatelessWidget {
  const _EmergencyContactCard({
    required this.emergencyNumber,
    required this.floorWarden,
    required this.onCopy,
  });

  final String emergencyNumber;
  final String floorWarden;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final fg = isDark ? const Color(0xFFFCA5A5) : AppTheme.alertCrimson;

    return Card(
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppTheme.alertCrimson.withAlpha(isDark ? 56 : 28),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.phone_in_talk_rounded, color: fg, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Emergency Contact',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    emergencyNumber,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  if (floorWarden.isNotEmpty)
                    Text(
                      'Warden: $floorWarden',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                ],
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: onCopy,
              style: FilledButton.styleFrom(
                backgroundColor:
                    AppTheme.alertCrimson.withAlpha(isDark ? 64 : 26),
                foregroundColor: fg,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: const Text('Copy'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.prepareSubtitle,
    required this.onPrepare,
    required this.onRespond,
    required this.onDecisions,
    required this.onProfile,
  });

  final String prepareSubtitle;
  final VoidCallback onPrepare;
  final VoidCallback onRespond;
  final VoidCallback onDecisions;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _QuickActionCard(
                icon: Icons.checklist_rounded,
                label: 'Prepare',
                subtitle: prepareSubtitle,
                accent: AppTheme.seedPrimary,
                onTap: onPrepare,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.health_and_safety_rounded,
                label: 'Respond',
                subtitle: 'Emergency guides',
                accent: AppTheme.warningAmber,
                onTap: onRespond,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _QuickActionCard(
                icon: Icons.history_edu_rounded,
                label: 'Decisions',
                subtitle: 'Scenarios & logs',
                accent: const Color(0xFF0284C7),
                onTap: onDecisions,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.badge_outlined,
                label: 'Office Profile',
                subtitle: 'Exits & theme',
                accent: const Color(0xFF7C3AED),
                onTap: onProfile,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color accent;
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
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: InkWell(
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
                  color: accent.withAlpha(isDark ? 48 : 24),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: accent, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityStepCard extends StatelessWidget {
  const _PriorityStepCard({required this.step});

  final _PriorityStep step;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final isCritical = step.priority == SafetyPriority.critical;
    final accent = isCritical ? AppTheme.alertCrimson : AppTheme.warningAmber;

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
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: accent.withAlpha(isDark ? 42 : 22),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(step.icon, color: accent, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    '${step.rank} · ${step.title}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                PriorityBadge(
                                  label: step.priority.label,
                                  priority: step.priority,
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              step.detail,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.38,
                                  ),
                            ),
                          ],
                        ),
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

class _EmptyActivityCard extends StatelessWidget {
  const _EmptyActivityCard({
    required this.onOpenGuides,
    required this.onOpenScenarios,
  });

  final VoidCallback onOpenGuides;
  final VoidCallback onOpenScenarios;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: scheme.outlineVariant.withAlpha(isDark ? 120 : 180),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withAlpha(isDark ? 140 : 180),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.history_toggle_off_rounded,
                color: scheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'No decisions logged yet',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Review a response guide or run an evacuation scenario to keep a record of your readiness here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: <Widget>[
                FilledButton.tonalIcon(
                  onPressed: onOpenGuides,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_rounded, size: 17),
                  label: const Text('Browse Guides'),
                ),
                OutlinedButton.icon(
                  onPressed: onOpenScenarios,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Try Scenarios'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EvacuationGuideBanner extends StatelessWidget {
  const _EvacuationGuideBanner({
    required this.reviewedCount,
    required this.totalGuides,
    required this.onOpenFireGuide,
    required this.onOpenFireSafety,
    required this.onOpenPrepSteps,
    required this.onOpenEvacChecklist,
    required this.onOpenProcedures,
    required this.onBrowseAll,
  });

  final int reviewedCount;
  final int totalGuides;
  final VoidCallback onOpenFireGuide;
  final VoidCallback onOpenFireSafety;
  final VoidCallback onOpenPrepSteps;
  final VoidCallback onOpenEvacChecklist;
  final VoidCallback onOpenProcedures;
  final VoidCallback onBrowseAll;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppTheme.warningAmber.withAlpha(isDark ? 34 : 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: AppTheme.warningAmber.withAlpha(isDark ? 95 : 65),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpenFireGuide,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.warningAmber.withAlpha(isDark ? 56 : 30),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.local_fire_department_rounded,
                      color: accent,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Emergency Evacuation Guide',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$reviewedCount/$totalGuides guides reviewed · Tap for Fire & Alarm steps',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    key: const Key('open_fire_safety_button'),
                    onPressed: onOpenFireSafety,
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          AppTheme.alertCrimson.withAlpha(isDark ? 56 : 24),
                      foregroundColor: isDark
                          ? const Color(0xFFFCA5A5)
                          : AppTheme.alertCrimson,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                    ),
                    label: const Text('Fire Instructions'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: onOpenPrepSteps,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.stairs_rounded, size: 16),
                    label: const Text('Prep Steps'),
                  ),
                  FilledButton.tonalIcon(
                    key: const Key('open_evac_checklist_button'),
                    onPressed: onOpenEvacChecklist,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.fact_check_outlined, size: 16),
                    label: const Text('Evac Checklist'),
                  ),
                  FilledButton.tonalIcon(
                    key: const Key('open_procedures_button'),
                    onPressed: onOpenProcedures,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.format_list_numbered_rounded, size: 16),
                    label: const Text('Procedures'),
                  ),
                  TextButton(
                    onPressed: onBrowseAll,
                    style: TextButton.styleFrom(
                      foregroundColor: accent,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text('All Guides'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DisclaimerFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withAlpha(140),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'General evacuation awareness only. Always follow your building\'s official emergency plan and floor warden instructions.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 11.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityStep {
  const _PriorityStep({
    required this.rank,
    required this.icon,
    required this.title,
    required this.detail,
    required this.priority,
  });

  final String rank;
  final IconData icon;
  final String title;
  final String detail;
  final SafetyPriority priority;
}

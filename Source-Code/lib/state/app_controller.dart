import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../models/checklist_item.dart';
import '../models/decision_record.dart';
import '../models/emergency_announcement.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_history_entry.dart';
import '../models/employee_status.dart';
import '../models/fire_alert.dart';
import '../models/incident_report.dart';
import '../models/office_profile.dart';
import '../models/response_guide.dart';
import '../services/local_storage_service.dart';
import '../services/readiness_calculator.dart';

/// Central ChangeNotifier orchestrating app state and local persistence.
class AppController extends ChangeNotifier {
  AppController({required this.storage});

  static const String profileKey = 'office_exit_profile_v1';
  static const String decisionsKey = 'office_exit_decisions_v1';
  static const String reviewedGuidesKey = 'office_exit_reviewed_guides_v1';
  static const String contactsKey = 'office_exit_contacts_v1';
  static const String checklistStateKey = 'office_exit_checklist_state_v1';
  static const String alertsKey = 'office_exit_alerts_v1';
  static const String reportsKey = 'office_exit_reports_v1';
  static const String evacChecklistKey = 'office_exit_evac_checklist_v1';
  static const String announcementsKey = 'office_exit_announcements_v1';
  static const String employeeStatusKey = 'office_exit_employee_status_v1';
  static const String trainingKey = 'office_exit_training_v1';
  static const String quizBestKey = 'office_exit_quiz_best_v1';
  static const String emergencyHistoryKey = 'office_exit_emergency_history_v1';
  static const String evacMilestonesKey = 'office_exit_evac_milestones_v1';

  final LocalStorageService storage;

  OfficeProfile _profile = const OfficeProfile();
  OfficeProfile get profile => _profile;

  final List<DecisionRecord> _decisions = <DecisionRecord>[];
  List<DecisionRecord> get decisions =>
      List<DecisionRecord>.unmodifiable(_decisions);

  final List<EmergencyContact> _contacts = <EmergencyContact>[
    const EmergencyContact(
      id: 'default-universal',
      name: 'Universal Emergency Line',
      phone: '112',
      category: EmergencyContactCategory.emergency,
      roleOrLocation: 'All-in-one emergency dispatch (India / EU)',
    ),
    const EmergencyContact(
      id: 'default-fire',
      name: 'Fire & Rescue Helpline',
      phone: '101',
      category: EmergencyContactCategory.emergency,
      roleOrLocation: 'Fire brigade dispatch (verify local region)',
    ),
    const EmergencyContact(
      id: 'default-ambulance',
      name: 'Ambulance & Medical Dispatch',
      phone: '102',
      category: EmergencyContactCategory.medical,
      roleOrLocation: 'Emergency medical response (108 where applicable)',
    ),
    const EmergencyContact(
      id: 'default-police',
      name: 'Police Emergency Control',
      phone: '100',
      category: EmergencyContactCategory.security,
      roleOrLocation: 'Security & law enforcement response',
    ),
    const EmergencyContact(
      id: 'default-security',
      name: '24/7 Building Security',
      phone: 'ext. 1000',
      category: EmergencyContactCategory.security,
      roleOrLocation: 'Ground Floor Lobby (sample ext. — update for site)',
    ),
    const EmergencyContact(
      id: 'default-facilities',
      name: 'Facilities & Electrical Desk',
      phone: 'ext. 2050',
      category: EmergencyContactCategory.facilities,
      roleOrLocation: 'Power, HVAC & fire door faults (sample ext.)',
    ),
    const EmergencyContact(
      id: 'default-first-aid',
      name: 'Floor 4 First-Aid Lead',
      phone: 'ext. 3040',
      category: EmergencyContactCategory.medical,
      roleOrLocation: 'North Corridor Cabinet (sample ext.)',
    ),
  ];
  List<EmergencyContact> get contacts =>
      List<EmergencyContact>.unmodifiable(_contacts);

  final List<FireAlert> _fireAlerts = <FireAlert>[
    FireAlert(
      id: 'alert-drill-scheduled',
      title: 'Scheduled Fire Evacuation Drill',
      message:
          'Review your primary and alternate stairwells and check in with your floor warden at the assembly point.',
      location: 'All Floors',
      severity: FireAlertSeverity.drill,
      issuedAt: DateTime(2026, 12, 24, 9, 0),
    ),
    FireAlert(
      id: 'alert-door-reminder',
      title: 'Keep Stairwell Fire Doors Closed',
      message:
          'Do not prop open stairwell doors. Closed fire doors contain smoke and protect evacuation routes.',
      location: 'Stairwells A & B',
      severity: FireAlertSeverity.warning,
      issuedAt: DateTime(2026, 12, 23, 15, 30),
    ),
  ];
  List<FireAlert> get fireAlerts => List<FireAlert>.unmodifiable(_fireAlerts);

  final List<IncidentReport> _incidentReports = <IncidentReport>[];
  List<IncidentReport> get incidentReports =>
      List<IncidentReport>.unmodifiable(_incidentReports);

  final List<EmergencyAnnouncement> _announcements = <EmergencyAnnouncement>[
    EmergencyAnnouncement(
      id: 'ann-drill-notice',
      title: 'Quarterly Evacuation Drill — Friday 10:00 AM',
      message:
          'All floors will practice stairwell evacuation to Zone A (North Courtyard). Review your primary and alternate routes before Friday.',
      audience: 'All Floors',
      priority: AnnouncementPriority.advisory,
      author: 'Building Safety Team',
      issuedAt: DateTime(2026, 12, 24, 8, 30),
      isPinned: true,
    ),
    EmergencyAnnouncement(
      id: 'ann-refuge-check',
      title: 'Area of Refuge Intercoms Verified',
      message:
          'Emergency intercom units beside Stairwell A on Floors 2–4 passed weekly inspection and are operational.',
      audience: 'Floor Wardens',
      priority: AnnouncementPriority.allClear,
      author: 'Facilities Operations',
      issuedAt: DateTime(2026, 12, 23, 14, 0),
      isRead: true,
    ),
  ];
  List<EmergencyAnnouncement> get announcements =>
      List<EmergencyAnnouncement>.unmodifiable(_announcements);

  int get unreadAnnouncementsCount =>
      _announcements.where((item) => !item.isRead).length;

  EmergencyAnnouncement? get featuredAnnouncement {
    for (final item in _announcements) {
      if (item.isPinned) {
        return item;
      }
    }
    return _announcements.isEmpty ? null : _announcements.first;
  }

  final List<EmployeeStatusEntry> _employeeStatuses = <EmployeeStatusEntry>[
    EmployeeStatusEntry(
      id: 'emp-1',
      name: 'Priya Nair',
      department: 'Engineering',
      floor: 'Floor 4',
      status: EvacuationStatus.safe,
      locationNote: 'Zone A — North Courtyard',
      updatedAt: DateTime(2026, 12, 24, 10, 4),
    ),
    EmployeeStatusEntry(
      id: 'emp-2',
      name: 'Marcus Chen',
      department: 'Product',
      floor: 'Floor 4',
      status: EvacuationStatus.evacuating,
      locationNote: 'Stairwell A (Level 2)',
      updatedAt: DateTime(2026, 12, 24, 10, 3),
    ),
    EmployeeStatusEntry(
      id: 'emp-3',
      name: 'Hannah Brooks',
      department: 'Operations',
      floor: 'Floor 3',
      status: EvacuationStatus.safe,
      locationNote: 'Zone A — North Courtyard',
      updatedAt: DateTime(2026, 12, 24, 10, 4),
    ),
    EmployeeStatusEntry(
      id: 'emp-4',
      name: 'David Patel',
      department: 'Finance',
      floor: 'Floor 4',
      status: EvacuationStatus.needsHelp,
      locationNote: 'Area of Refuge (Floor 4)',
      updatedAt: DateTime(2026, 12, 24, 10, 2),
    ),
    EmployeeStatusEntry(
      id: 'emp-5',
      name: 'Sofia Reyes',
      department: 'Design',
      floor: 'Floor 2',
      status: EvacuationStatus.unaccounted,
      locationNote: 'Last seen West Wing',
      updatedAt: DateTime(2026, 12, 24, 10, 0),
    ),
  ];
  List<EmployeeStatusEntry> get employeeStatuses =>
      List<EmployeeStatusEntry>.unmodifiable(_employeeStatuses);

  int get safeEmployeesCount => _employeeStatuses
      .where((item) => item.status == EvacuationStatus.safe)
      .length;
  int get evacuatingEmployeesCount => _employeeStatuses
      .where((item) => item.status == EvacuationStatus.evacuating)
      .length;
  int get needsHelpEmployeesCount => _employeeStatuses
      .where((item) => item.status == EvacuationStatus.needsHelp)
      .length;
  int get unaccountedEmployeesCount => _employeeStatuses
      .where((item) => item.status == EvacuationStatus.unaccounted)
      .length;

  int get openIncidentReportsCount => _incidentReports
      .where((report) => report.status != IncidentStatus.resolved)
      .length;

  bool get hasActiveFireEmergency => _fireAlerts.any(
        (alert) => alert.isActive && alert.severity == FireAlertSeverity.emergency,
      );

  FireAlert? get activeEmergencyAlert {
    for (final alert in _fireAlerts) {
      if (alert.isActive && alert.severity == FireAlertSeverity.emergency) {
        return alert;
      }
    }
    return null;
  }

  int get unacknowledgedAlertsCount =>
      _fireAlerts.where((alert) => !alert.isAcknowledged).length;

  final Map<String, DateTime> _reviewedGuides = <String, DateTime>{};
  final Map<String, Map<String, dynamic>> _checklistState =
      <String, Map<String, dynamic>>{};
  final Set<String> _evacCompletedIds = <String>{};
  final Set<String> _completedTrainingIds = <String>{};
  final Set<String> _completedEvacMilestones = <String>{};
  int? _bestQuizScore;

  static const int totalEvacMilestones = 5;

  bool isEvacMilestoneDone(String milestoneId) =>
      _completedEvacMilestones.contains(milestoneId);
  int get completedEvacMilestonesCount => _completedEvacMilestones.length;

  /// Combined evacuation progress ratio (0.0 to 1.0) across live steps,
  /// employee roll-call safety, milestones, checklist, and reviewed guides.
  double get overallEvacuationProgress {
    final stepsRatio = totalEvacuationSteps == 0
        ? 0.0
        : evacCompletedCount / totalEvacuationSteps;
    final safeRatio = _employeeStatuses.isEmpty
        ? 0.0
        : safeEmployeesCount / _employeeStatuses.length;
    final milestonesRatio = totalEvacMilestones == 0
        ? 0.0
        : _completedEvacMilestones.length / totalEvacMilestones;
    final checklistTotal = checklistItems.length;
    final checklistRatio =
        checklistTotal == 0 ? 0.0 : checklistCompletedCount / checklistTotal;
    final guidesTotal = SeedData.responseGuides.length;
    final guidesRatio =
        guidesTotal == 0 ? 0.0 : reviewedGuidesCount / guidesTotal;
    return (stepsRatio * 0.25 +
            safeRatio * 0.25 +
            milestonesRatio * 0.2 +
            checklistRatio * 0.15 +
            guidesRatio * 0.15)
        .clamp(0.0, 1.0);
  }

  final List<EmergencyHistoryEntry> _emergencyHistory = <EmergencyHistoryEntry>[
    EmergencyHistoryEntry(
      id: 'hist-q4-drill',
      title: 'Q4 Full-Building Fire Evacuation Drill',
      category: EmergencyHistoryCategory.fireDrill,
      outcome: EmergencyHistoryOutcome.completed,
      location: 'All Floors → Zone A (North Courtyard)',
      summary:
          'All floor wardens confirmed clear stairwells and completed roll call with zero blocked exits reported.',
      occurredAt: DateTime(2026, 12, 10, 10, 15),
      durationMinutes: 6,
      evacueesCount: 148,
      recordedBy: 'Chief Floor Warden',
    ),
    EmergencyHistoryEntry(
      id: 'hist-smoke-sensor',
      title: 'Pantry Smoke Sensor Activation',
      category: EmergencyHistoryCategory.hazard,
      outcome: EmergencyHistoryOutcome.resolved,
      location: 'Floor 4 East Pantry',
      summary:
          'Overheated toaster triggered localized alert. Area evacuated safely, ventilated, and inspected by Facilities before All-Clear.',
      occurredAt: DateTime(2026, 11, 22, 13, 40),
      durationMinutes: 12,
      evacueesCount: 42,
      recordedBy: 'Building Security',
    ),
    EmergencyHistoryEntry(
      id: 'hist-medical-lobby',
      title: 'Lobby Visitor Fainting Response',
      category: EmergencyHistoryCategory.medical,
      outcome: EmergencyHistoryOutcome.resolved,
      location: 'Ground Floor Main Lobby',
      summary:
          'First-aid lead applied DR. ABC survey and stayed with visitor until paramedics arrived and escorted them out.',
      occurredAt: DateTime(2026, 11, 4, 11, 20),
      durationMinutes: 9,
      recordedBy: 'First-Aid Lead',
    ),
    EmergencyHistoryEntry(
      id: 'hist-power-test',
      title: 'Scheduled Backup Power & Lighting Test',
      category: EmergencyHistoryCategory.powerOutage,
      outcome: EmergencyHistoryOutcome.completed,
      location: 'All Floors & Stairwells A / B',
      summary:
          'Emergency stairwell lights and fail-safe maglock exit doors transitioned properly during simulated outage.',
      occurredAt: DateTime(2026, 10, 18, 17, 5),
      durationMinutes: 15,
      recordedBy: 'Facilities Operations',
    ),
  ];

  List<EmergencyHistoryEntry> get emergencyHistory =>
      List<EmergencyHistoryEntry>.unmodifiable(_emergencyHistory);

  int get historyDrillsCount => _emergencyHistory
      .where((entry) => entry.category == EmergencyHistoryCategory.fireDrill)
      .length;

  int get historyResolvedCount => _emergencyHistory
      .where(
        (entry) =>
            entry.outcome == EmergencyHistoryOutcome.resolved ||
            entry.outcome == EmergencyHistoryOutcome.completed,
      )
      .length;

  int? get historyAverageDurationMinutes {
    final samples = _emergencyHistory
        .where((entry) => entry.durationMinutes != null)
        .map((entry) => entry.durationMinutes!)
        .toList(growable: false);
    if (samples.isEmpty) {
      return null;
    }
    final total = samples.reduce((a, b) => a + b);
    return (total / samples.length).round();
  }

  static const int totalEvacuationSteps = 12;
  static const int totalTrainingModules = 5;
  static const int totalQuizQuestions = 8;

  int? get bestQuizScore => _bestQuizScore;

  bool isTrainingCompleted(String moduleId) =>
      _completedTrainingIds.contains(moduleId);
  int get completedTrainingCount => _completedTrainingIds.length;

  bool isEvacStepCompleted(String stepId) => _evacCompletedIds.contains(stepId);
  int get evacCompletedCount => _evacCompletedIds.length;
  Set<String> get completedEvacStepIds =>
      Set<String>.unmodifiable(_evacCompletedIds);

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  ThemeMode get themeMode => _profile.themeMode;

  /// Offline building safety checklist merged with saved completion state.
  List<ChecklistItem> get checklistItems => SeedData.checklistItems
      .map((item) => item.applyState(_checklistState[item.id]))
      .toList(growable: false);

  /// Count of completed building safety checklist items.
  int get checklistCompletedCount =>
      checklistItems.where((item) => item.isCompleted).length;

  /// Count of uncompleted critical checklist items.
  int get checklistCriticalRemaining => checklistItems
      .where(
        (item) => item.priority == SafetyPriority.critical && !item.isCompleted,
      )
      .length;

  /// Priority-weighted completion ratio (0.0 to 1.0) for the safety checklist.
  double get checklistWeightedProgress =>
      ReadinessCalculator.weightedScoreChecklist(checklistItems);

  /// Offline-first response guides merged with user review timestamps.
  List<ResponseGuide> get responseGuides => SeedData.responseGuides
      .map(
        (guide) => guide.copyWith(lastReviewedAt: _reviewedGuides[guide.id]),
      )
      .toList(growable: false);

  /// Total number of emergency evacuation guides reviewed by the user.
  int get reviewedGuidesCount => _reviewedGuides.length;

  /// Whether employee safety guidelines have been acknowledged in the logbook.
  bool get hasAcknowledgedEmployeeGuidelines =>
      _decisions.any((record) => record.refId == 'employee_guidelines');

  /// Whether a specific response guide has been marked as reviewed.
  bool isGuideReviewed(String guideId) => _reviewedGuides.containsKey(guideId);

  /// Lookup a single guide with its current review timestamp.
  ResponseGuide? guideById(String guideId) {
    for (final guide in responseGuides) {
      if (guide.id == guideId) {
        return guide;
      }
    }
    return null;
  }

  /// Count of key office evacuation fields filled in by the user (out of 5).
  int get profileFieldsCompleted {
    var count = 0;
    if (_profile.floor.trim().isNotEmpty) count++;
    if (_profile.primaryExit.trim().isNotEmpty) count++;
    if (_profile.alternateExit.trim().isNotEmpty) count++;
    if (_profile.assemblyPoint.trim().isNotEmpty) count++;
    if (_profile.emergencyNumber.trim().isNotEmpty) count++;
    return count;
  }

  /// Overall readiness score (0.0 to 1.0) based on configured office exit details.
  double get readinessScore => profileFieldsCompleted / 5;

  Future<void> load() async {
    final rawProfile = await storage.readString(profileKey);
    if (rawProfile != null && rawProfile.isNotEmpty) {
      final decoded = jsonDecode(rawProfile);
      if (decoded is Map<String, dynamic>) {
        _profile = OfficeProfile.fromJson(decoded);
      }
    }

    final rawDecisions = await storage.readString(decisionsKey);
    if (rawDecisions != null && rawDecisions.isNotEmpty) {
      final decoded = jsonDecode(rawDecisions);
      if (decoded is List<dynamic>) {
        _decisions
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(DecisionRecord.fromJson),
          );
      }
    }

    final rawReviewed = await storage.readString(reviewedGuidesKey);
    if (rawReviewed != null && rawReviewed.isNotEmpty) {
      final decoded = jsonDecode(rawReviewed);
      if (decoded is Map<String, dynamic>) {
        _reviewedGuides.clear();
        for (final entry in decoded.entries) {
          final value = entry.value;
          if (value is String) {
            final parsed = DateTime.tryParse(value);
            if (parsed != null) {
              _reviewedGuides[entry.key] = parsed;
            }
          }
        }
      }
    }

    final rawContacts = await storage.readString(contactsKey);
    if (rawContacts != null && rawContacts.isNotEmpty) {
      final decoded = jsonDecode(rawContacts);
      if (decoded is List<dynamic>) {
        _contacts
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(EmergencyContact.fromJson),
          );
      }
    }

    final rawChecklist = await storage.readString(checklistStateKey);
    if (rawChecklist != null && rawChecklist.isNotEmpty) {
      final decoded = jsonDecode(rawChecklist);
      if (decoded is Map<String, dynamic>) {
        _checklistState.clear();
        for (final entry in decoded.entries) {
          final value = entry.value;
          if (value is Map<String, dynamic>) {
            _checklistState[entry.key] = value;
          }
        }
      }
    }

    final rawAlerts = await storage.readString(alertsKey);
    if (rawAlerts != null && rawAlerts.isNotEmpty) {
      final decoded = jsonDecode(rawAlerts);
      if (decoded is List<dynamic>) {
        _fireAlerts
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(FireAlert.fromJson),
          );
      }
    }

    final rawReports = await storage.readString(reportsKey);
    if (rawReports != null && rawReports.isNotEmpty) {
      final decoded = jsonDecode(rawReports);
      if (decoded is List<dynamic>) {
        _incidentReports
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(IncidentReport.fromJson),
          );
      }
    }

    final rawEvac = await storage.readString(evacChecklistKey);
    if (rawEvac != null && rawEvac.isNotEmpty) {
      final decoded = jsonDecode(rawEvac);
      if (decoded is List<dynamic>) {
        _evacCompletedIds
          ..clear()
          ..addAll(decoded.whereType<String>());
      }
    }

    final rawAnnouncements = await storage.readString(announcementsKey);
    if (rawAnnouncements != null && rawAnnouncements.isNotEmpty) {
      final decoded = jsonDecode(rawAnnouncements);
      if (decoded is List<dynamic>) {
        _announcements
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(EmergencyAnnouncement.fromJson),
          );
      }
    }

    final rawStatuses = await storage.readString(employeeStatusKey);
    if (rawStatuses != null && rawStatuses.isNotEmpty) {
      final decoded = jsonDecode(rawStatuses);
      if (decoded is List<dynamic>) {
        _employeeStatuses
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(EmployeeStatusEntry.fromJson),
          );
      }
    }

    final rawTraining = await storage.readString(trainingKey);
    if (rawTraining != null && rawTraining.isNotEmpty) {
      final decoded = jsonDecode(rawTraining);
      if (decoded is List<dynamic>) {
        _completedTrainingIds
          ..clear()
          ..addAll(decoded.whereType<String>());
      }
    }

    final rawQuizBest = await storage.readString(quizBestKey);
    if (rawQuizBest != null && rawQuizBest.isNotEmpty) {
      _bestQuizScore = int.tryParse(rawQuizBest);
    }

    final rawHistory = await storage.readString(emergencyHistoryKey);
    if (rawHistory != null && rawHistory.isNotEmpty) {
      final decoded = jsonDecode(rawHistory);
      if (decoded is List<dynamic>) {
        _emergencyHistory
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(EmergencyHistoryEntry.fromJson),
          );
      }
    }

    final rawMilestones = await storage.readString(evacMilestonesKey);
    if (rawMilestones != null && rawMilestones.isNotEmpty) {
      final decoded = jsonDecode(rawMilestones);
      if (decoded is List<dynamic>) {
        _completedEvacMilestones
          ..clear()
          ..addAll(decoded.whereType<String>());
      }
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateProfile(OfficeProfile updated) async {
    _profile = updated;
    notifyListeners();
    await storage.writeString(profileKey, jsonEncode(_profile.toJson()));
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    if (_profile.themeMode == mode) {
      return;
    }
    await updateProfile(_profile.copyWith(themeMode: mode));
  }

  Future<void> markGuideReviewed(String guideId) async {
    final guide = guideById(guideId);
    if (guide == null) {
      return;
    }
    final now = DateTime.now();
    _reviewedGuides[guide.id] = now;

    final record = DecisionRecord(
      id: 'guide_${guide.id}_${now.microsecondsSinceEpoch}',
      type: DecisionType.guideReviewed,
      refId: guide.id,
      title: guide.title,
      selectedOption: 'Guide reviewed (${guide.hazardType})',
      outcomeNote: 'Reviewed ${guide.steps.length} evacuation steps.',
      wasRecommended: true,
      recordedAt: now,
    );
    _decisions.insert(0, record);
    notifyListeners();

    final encodedReviewed = _reviewedGuides.map(
      (key, value) => MapEntry<String, String>(key, value.toIso8601String()),
    );
    await storage.writeString(reviewedGuidesKey, jsonEncode(encodedReviewed));
    await storage.writeString(
      decisionsKey,
      jsonEncode(_decisions.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> addContact(EmergencyContact contact) async {
    _contacts.insert(0, contact);
    notifyListeners();
    await _persistContacts();
  }

  Future<void> removeContact(String contactId) async {
    _contacts.removeWhere((item) => item.id == contactId);
    notifyListeners();
    await _persistContacts();
  }

  Future<void> _persistContacts() async {
    await storage.writeString(
      contactsKey,
      jsonEncode(_contacts.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> toggleChecklistItem(String itemId) async {
    final beforeItems = checklistItems;
    ChecklistItem? target;
    for (final item in beforeItems) {
      if (item.id == itemId) {
        target = item;
        break;
      }
    }
    if (target == null) {
      return;
    }

    final wasAllDone =
        beforeItems.isNotEmpty && beforeItems.every((i) => i.isCompleted);
    final wasCriticalDone = beforeItems
        .where((i) => i.priority == SafetyPriority.critical)
        .every((i) => i.isCompleted);

    final now = DateTime.now();
    final updated = target.copyWith(
      isCompleted: !target.isCompleted,
      updatedAt: now,
    );
    _checklistState[itemId] = updated.toStateJson();

    final afterItems = checklistItems;
    final isAllDone =
        afterItems.isNotEmpty && afterItems.every((i) => i.isCompleted);
    final isCriticalDone = afterItems
        .where((i) => i.priority == SafetyPriority.critical)
        .every((i) => i.isCompleted);

    var decisionsChanged = false;
    if (!wasAllDone && isAllDone) {
      _decisions.insert(
        0,
        DecisionRecord(
          id: 'milestone_all_${now.microsecondsSinceEpoch}',
          type: DecisionType.checklistMilestone,
          refId: 'checklist_all',
          title: 'Building Safety Checklist Complete',
          selectedOption: 'All ${afterItems.length} safety checks verified',
          outcomeNote: '100% of building safety checklist items completed.',
          wasRecommended: true,
          recordedAt: now,
        ),
      );
      decisionsChanged = true;
    } else if (!wasCriticalDone && isCriticalDone) {
      _decisions.insert(
        0,
        DecisionRecord(
          id: 'milestone_critical_${now.microsecondsSinceEpoch}',
          type: DecisionType.checklistMilestone,
          refId: 'checklist_critical',
          title: 'All Critical Safety Checks Complete',
          selectedOption: 'Critical evacuation items verified',
          outcomeNote: 'Every critical-priority item is checked off.',
          wasRecommended: true,
          recordedAt: now,
        ),
      );
      decisionsChanged = true;
    }

    notifyListeners();
    await storage.writeString(checklistStateKey, jsonEncode(_checklistState));
    if (decisionsChanged) {
      await storage.writeString(
        decisionsKey,
        jsonEncode(_decisions.map((item) => item.toJson()).toList()),
      );
    }
  }

  Future<void> resetChecklist() async {
    _checklistState.clear();
    notifyListeners();
    await storage.remove(checklistStateKey);
  }

  Future<void> addFireAlert(FireAlert alert) async {
    _fireAlerts.insert(0, alert);
    notifyListeners();
    await _persistAlerts();
  }

  Future<void> triggerFireEmergency({
    required String location,
    required String message,
  }) async {
    final now = DateTime.now();
    final alert = FireAlert(
      id: 'fire_emergency_${now.microsecondsSinceEpoch}',
      title: 'ACTIVE FIRE ALARM — Evacuate Now',
      message: message.trim().isEmpty
          ? 'Leave the building immediately via the nearest clear stairwell. Never use elevators.'
          : message.trim(),
      location: location.trim().isEmpty ? 'Current Office Floor' : location.trim(),
      severity: FireAlertSeverity.emergency,
      issuedAt: now,
      isAcknowledged: false,
      isActive: true,
    );
    _fireAlerts.insert(0, alert);
    _decisions.insert(
      0,
      DecisionRecord(
        id: 'alert_log_${now.microsecondsSinceEpoch}',
        type: DecisionType.scenario,
        refId: alert.id,
        title: 'Fire Emergency Alert Activated',
        selectedOption: alert.location,
        outcomeNote: alert.message,
        wasRecommended: true,
        recordedAt: now,
      ),
    );
    notifyListeners();
    await _persistAlerts();
    await storage.writeString(
      decisionsKey,
      jsonEncode(_decisions.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> acknowledgeAlert(String alertId) async {
    final index = _fireAlerts.indexWhere((alert) => alert.id == alertId);
    if (index == -1) {
      return;
    }
    _fireAlerts[index] = _fireAlerts[index].copyWith(isAcknowledged: true);
    notifyListeners();
    await _persistAlerts();
  }

  Future<void> issueAllClear(String alertId) async {
    final index = _fireAlerts.indexWhere((alert) => alert.id == alertId);
    if (index == -1) {
      return;
    }
    final resolved = _fireAlerts[index];
    _fireAlerts[index] = resolved.copyWith(
      isActive: false,
      isAcknowledged: true,
    );
    final now = DateTime.now();
    _fireAlerts.insert(
      0,
      FireAlert(
        id: 'all_clear_${now.microsecondsSinceEpoch}',
        title: 'All Clear — Alert Resolved',
        message:
            'Emergency status for ${resolved.location} has been resolved. Confirm with your floor warden before re-entering.',
        location: resolved.location,
        severity: FireAlertSeverity.allClear,
        issuedAt: now,
        isAcknowledged: true,
        isActive: false,
      ),
    );
    notifyListeners();
    await _persistAlerts();
  }

  Future<void> clearAcknowledgedAlerts() async {
    _fireAlerts.removeWhere((alert) => alert.isAcknowledged && !alert.isActive);
    notifyListeners();
    await _persistAlerts();
  }

  Future<void> _persistAlerts() async {
    await storage.writeString(
      alertsKey,
      jsonEncode(_fireAlerts.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> acknowledgeEmployeeGuidelines(int sectionCount) async {
    final now = DateTime.now();
    _decisions.insert(
      0,
      DecisionRecord(
        id: 'guidelines_${now.microsecondsSinceEpoch}',
        type: DecisionType.guideReviewed,
        refId: 'employee_guidelines',
        title: 'Employee Safety Guidelines',
        selectedOption: 'Policy acknowledged',
        outcomeNote: 'Reviewed $sectionCount workplace safety guideline sections.',
        wasRecommended: true,
        recordedAt: now,
      ),
    );
    notifyListeners();
    await storage.writeString(
      decisionsKey,
      jsonEncode(_decisions.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> submitIncidentReport(IncidentReport report) async {
    _incidentReports.insert(0, report);
    _decisions.insert(
      0,
      DecisionRecord(
        id: 'report_log_${report.reportedAt.microsecondsSinceEpoch}',
        type: DecisionType.scenario,
        refId: report.id,
        title: 'Reported: ${report.title}',
        selectedOption: '${report.type.label} · ${report.location}',
        outcomeNote: report.description,
        wasRecommended: true,
        recordedAt: report.reportedAt,
      ),
    );
    notifyListeners();
    await _persistReports();
    await storage.writeString(
      decisionsKey,
      jsonEncode(_decisions.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> updateIncidentStatus(
    String reportId,
    IncidentStatus status,
  ) async {
    final index = _incidentReports.indexWhere((item) => item.id == reportId);
    if (index == -1) {
      return;
    }
    _incidentReports[index] =
        _incidentReports[index].copyWith(status: status);
    notifyListeners();
    await _persistReports();
  }

  Future<void> deleteIncidentReport(String reportId) async {
    _incidentReports.removeWhere((item) => item.id == reportId);
    notifyListeners();
    await _persistReports();
  }

  Future<void> _persistReports() async {
    await storage.writeString(
      reportsKey,
      jsonEncode(_incidentReports.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> toggleEvacStep(String stepId) async {
    final wasComplete = _evacCompletedIds.length >= totalEvacuationSteps;
    if (_evacCompletedIds.contains(stepId)) {
      _evacCompletedIds.remove(stepId);
    } else {
      _evacCompletedIds.add(stepId);
    }
    final isComplete = _evacCompletedIds.length >= totalEvacuationSteps;

    var decisionsChanged = false;
    if (!wasComplete && isComplete) {
      final now = DateTime.now();
      _decisions.insert(
        0,
        DecisionRecord(
          id: 'evac_run_${now.microsecondsSinceEpoch}',
          type: DecisionType.checklistMilestone,
          refId: 'evacuation_checklist_complete',
          title: 'Evacuation Checklist Completed',
          selectedOption: 'All $totalEvacuationSteps live exit steps checked',
          outcomeNote:
              'Completed evacuation procedure from alarm response through assembly check-in.',
          wasRecommended: true,
          recordedAt: now,
        ),
      );
      decisionsChanged = true;
    }

    notifyListeners();
    await storage.writeString(
      evacChecklistKey,
      jsonEncode(_evacCompletedIds.toList()),
    );
    if (decisionsChanged) {
      await storage.writeString(
        decisionsKey,
        jsonEncode(_decisions.map((item) => item.toJson()).toList()),
      );
    }
  }

  Future<void> resetEvacChecklist() async {
    _evacCompletedIds.clear();
    notifyListeners();
    await storage.remove(evacChecklistKey);
  }

  Future<void> publishAnnouncement(EmergencyAnnouncement announcement) async {
    _announcements.insert(0, announcement);
    notifyListeners();
    await _persistAnnouncements();
  }

  Future<void> togglePinAnnouncement(String announcementId) async {
    final index =
        _announcements.indexWhere((item) => item.id == announcementId);
    if (index == -1) {
      return;
    }
    _announcements[index] = _announcements[index].copyWith(
      isPinned: !_announcements[index].isPinned,
    );
    notifyListeners();
    await _persistAnnouncements();
  }

  Future<void> markAnnouncementRead(String announcementId) async {
    final index =
        _announcements.indexWhere((item) => item.id == announcementId);
    if (index == -1) {
      return;
    }
    _announcements[index] = _announcements[index].copyWith(isRead: true);
    notifyListeners();
    await _persistAnnouncements();
  }

  Future<void> markAllAnnouncementsRead() async {
    for (var i = 0; i < _announcements.length; i++) {
      if (!_announcements[i].isRead) {
        _announcements[i] = _announcements[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
    await _persistAnnouncements();
  }

  Future<void> deleteAnnouncement(String announcementId) async {
    _announcements.removeWhere((item) => item.id == announcementId);
    notifyListeners();
    await _persistAnnouncements();
  }

  Future<void> _persistAnnouncements() async {
    await storage.writeString(
      announcementsKey,
      jsonEncode(_announcements.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> updateEmployeeStatus(
    String employeeId,
    EvacuationStatus status, {
    String? locationNote,
  }) async {
    final index = _employeeStatuses.indexWhere((item) => item.id == employeeId);
    if (index == -1) {
      return;
    }
    _employeeStatuses[index] = _employeeStatuses[index].copyWith(
      status: status,
      locationNote: locationNote,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persistEmployeeStatuses();
  }

  Future<void> addEmployeeStatus(EmployeeStatusEntry entry) async {
    _employeeStatuses.insert(0, entry);
    notifyListeners();
    await _persistEmployeeStatuses();
  }

  Future<void> removeEmployeeStatus(String employeeId) async {
    _employeeStatuses.removeWhere((item) => item.id == employeeId);
    notifyListeners();
    await _persistEmployeeStatuses();
  }

  Future<void> resetAllEmployeeStatuses() async {
    final now = DateTime.now();
    for (var i = 0; i < _employeeStatuses.length; i++) {
      _employeeStatuses[i] = _employeeStatuses[i].copyWith(
        status: EvacuationStatus.unaccounted,
        updatedAt: now,
      );
    }
    notifyListeners();
    await _persistEmployeeStatuses();
  }

  Future<void> _persistEmployeeStatuses() async {
    await storage.writeString(
      employeeStatusKey,
      jsonEncode(_employeeStatuses.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> completeTrainingModule({
    required String moduleId,
    required String title,
  }) async {
    final isNew = _completedTrainingIds.add(moduleId);
    final now = DateTime.now();
    if (isNew) {
      _decisions.insert(
        0,
        DecisionRecord(
          id: 'training_${moduleId}_${now.microsecondsSinceEpoch}',
          type: DecisionType.guideReviewed,
          refId: moduleId,
          title: 'Training: $title',
          selectedOption: 'Module completed',
          outcomeNote: 'Finished safety training module and knowledge check.',
          wasRecommended: true,
          recordedAt: now,
        ),
      );
    }
    notifyListeners();
    await storage.writeString(
      trainingKey,
      jsonEncode(_completedTrainingIds.toList()),
    );
    if (isNew) {
      await storage.writeString(
        decisionsKey,
        jsonEncode(_decisions.map((item) => item.toJson()).toList()),
      );
    }
  }

  Future<void> recordQuizAttempt({
    required int score,
    required int total,
  }) async {
    if (_bestQuizScore == null || score > _bestQuizScore!) {
      _bestQuizScore = score;
      await storage.writeString(quizBestKey, '$score');
    }
    final now = DateTime.now();
    final percent = total == 0 ? 0 : ((score / total) * 100).round();
    _decisions.insert(
      0,
      DecisionRecord(
        id: 'quiz_${now.microsecondsSinceEpoch}',
        type: DecisionType.scenario,
        refId: 'safety_awareness_quiz',
        title: 'Safety Awareness Quiz',
        selectedOption: 'Scored $score/$total ($percent%)',
        outcomeNote: percent >= 75
            ? 'Passed office safety awareness check.'
            : 'Review evacuation guides and retake to improve.',
        wasRecommended: percent >= 75,
        recordedAt: now,
      ),
    );
    notifyListeners();
    await storage.writeString(
      decisionsKey,
      jsonEncode(_decisions.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> addEmergencyHistoryEntry(EmergencyHistoryEntry entry) async {
    _emergencyHistory.insert(0, entry);
    _decisions.insert(
      0,
      DecisionRecord(
        id: 'history_log_${entry.occurredAt.microsecondsSinceEpoch}',
        type: DecisionType.scenario,
        refId: entry.id,
        title: entry.title,
        selectedOption: '${entry.category.label} · ${entry.outcome.label}',
        outcomeNote: entry.summary,
        wasRecommended: entry.outcome != EmergencyHistoryOutcome.escalated,
        recordedAt: entry.occurredAt,
      ),
    );
    notifyListeners();
    await _persistEmergencyHistory();
    await storage.writeString(
      decisionsKey,
      jsonEncode(_decisions.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> deleteEmergencyHistoryEntry(String entryId) async {
    _emergencyHistory.removeWhere((item) => item.id == entryId);
    notifyListeners();
    await _persistEmergencyHistory();
  }

  Future<void> clearEmergencyHistory() async {
    _emergencyHistory.clear();
    notifyListeners();
    await _persistEmergencyHistory();
  }

  Future<void> _persistEmergencyHistory() async {
    await storage.writeString(
      emergencyHistoryKey,
      jsonEncode(_emergencyHistory.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> toggleEvacMilestone(String milestoneId) async {
    final wasDone = _completedEvacMilestones.length >= totalEvacMilestones;
    if (_completedEvacMilestones.contains(milestoneId)) {
      _completedEvacMilestones.remove(milestoneId);
    } else {
      _completedEvacMilestones.add(milestoneId);
    }
    final isDone = _completedEvacMilestones.length >= totalEvacMilestones;

    var decisionsChanged = false;
    if (!wasDone && isDone) {
      final now = DateTime.now();
      _decisions.insert(
        0,
        DecisionRecord(
          id: 'tracker_complete_${now.microsecondsSinceEpoch}',
          type: DecisionType.checklistMilestone,
          refId: 'evac_progress_milestones',
          title: 'Evacuation Progress Milestones Complete',
          selectedOption: 'All $totalEvacMilestones evacuation phases verified',
          outcomeNote:
              'Alarm verification through All-Clear confirmed in Progress Tracker.',
          wasRecommended: true,
          recordedAt: now,
        ),
      );
      decisionsChanged = true;
    }

    notifyListeners();
    await storage.writeString(
      evacMilestonesKey,
      jsonEncode(_completedEvacMilestones.toList()),
    );
    if (decisionsChanged) {
      await storage.writeString(
        decisionsKey,
        jsonEncode(_decisions.map((item) => item.toJson()).toList()),
      );
    }
  }

  Future<void> resetEvacMilestones() async {
    _completedEvacMilestones.clear();
    notifyListeners();
    await storage.remove(evacMilestonesKey);
  }

  /// Holistic Office Safety Management System readiness index (0.0 to 1.0).
  double get overallSystemReadinessScore {
    final profileRatio = profileFieldsCompleted / 5;
    final checklistTotal = checklistItems.length;
    final checklistRatio =
        checklistTotal == 0 ? 0.0 : checklistCompletedCount / checklistTotal;
    final guidesTotal = SeedData.responseGuides.length;
    final guidesRatio =
        guidesTotal == 0 ? 0.0 : reviewedGuidesCount / guidesTotal;
    final trainingRatio = totalTrainingModules == 0
        ? 0.0
        : completedTrainingCount / totalTrainingModules;
    final quizRatio = _bestQuizScore == null
        ? 0.0
        : (_bestQuizScore! / totalQuizQuestions).clamp(0.0, 1.0);
    final evacRatio = overallEvacuationProgress;

    return (profileRatio * 0.2 +
            checklistRatio * 0.2 +
            guidesRatio * 0.15 +
            trainingRatio * 0.15 +
            quizRatio * 0.1 +
            evacRatio * 0.2)
        .clamp(0.0, 1.0);
  }

  /// Builds a concise plain-text Office Safety Status Report for clipboard export.
  String generateSafetyStatusReport() {
    final pct = (overallSystemReadinessScore * 100).round();
    final now = DateTime.now().toLocal();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final floor = _profile.floor.trim().isEmpty ? 'Not set' : _profile.floor.trim();
    final primaryExit = _profile.primaryExit.trim().isEmpty
        ? 'Not set'
        : _profile.primaryExit.trim();
    final assembly = _profile.assemblyPoint.trim().isEmpty
        ? 'Not set'
        : _profile.assemblyPoint.trim();
    final emergencyNum = _profile.emergencyNumber.trim().isEmpty
        ? 'Not set'
        : _profile.emergencyNumber.trim();
    final quizLabel = _bestQuizScore == null
        ? 'Not taken'
        : '$_bestQuizScore/$totalQuizQuestions';

    return <String>[
      'OFFICE EXIT — SAFETY MANAGEMENT STATUS REPORT',
      'Generated: $dateStr',
      'System Readiness Index: $pct%',
      '',
      'Office Profile',
      '- Floor: $floor',
      '- Primary Exit: $primaryExit',
      '- Assembly Point: $assembly',
      '- Emergency #: $emergencyNum',
      '',
      'Live Operations',
      '- Active Fire Emergency: ${hasActiveFireEmergency ? 'YES — EVACUATE' : 'No (Standby)'}',
      '- Unread Safety Alerts: $unacknowledgedAlertsCount',
      '- Open Incident Reports: $openIncidentReportsCount',
      '- Unread Announcements: $unreadAnnouncementsCount',
      '- Employees Safe: $safeEmployeesCount/${_employeeStatuses.length} ($needsHelpEmployeesCount need help)',
      '- Evac Progress Phases: $completedEvacMilestonesCount/$totalEvacMilestones',
      '- Live Evac Checklist: $evacCompletedCount/$totalEvacuationSteps',
      '',
      'Compliance & Training',
      '- Building Safety Checklist: $checklistCompletedCount/${checklistItems.length}',
      '- Response Guides Reviewed: $reviewedGuidesCount/${SeedData.responseGuides.length}',
      '- Safety Training Modules: $completedTrainingCount/$totalTrainingModules',
      '- Best Quiz Score: $quizLabel',
      '- Guidelines Acknowledged: ${hasAcknowledgedEmployeeGuidelines ? 'Yes' : 'Pending'}',
      '- History Records Logged: ${_emergencyHistory.length}',
    ].join('\n');
  }

  /// Clears all persisted local state and resets the in-memory controller cleanly.
  Future<void> resetAllLocalData() async {
    _profile = const OfficeProfile();
    _decisions.clear();
    _reviewedGuides.clear();
    _checklistState.clear();
    _evacCompletedIds.clear();
    _completedTrainingIds.clear();
    _completedEvacMilestones.clear();
    _incidentReports.clear();
    _bestQuizScore = null;
    notifyListeners();
    await storage.clear();
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_exit/app.dart';
import 'package:office_exit/services/local_storage_service.dart';

void main() {
  testWidgets('AppShell switches between all four bottom navigation tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OfficeExitApp());
    await tester.pumpAndSettle();

    expect(find.text('Top Safety Priorities'), findsOneWidget);

    await tester.tap(find.text('Prepare').last);
    await tester.pumpAndSettle();
    expect(find.text('Preparation Checklist'), findsOneWidget);

    await tester.tap(find.text('Respond').last);
    await tester.pumpAndSettle();
    expect(find.text('Emergency Response Guides'), findsOneWidget);

    await tester.tap(find.text('Decisions').last);
    await tester.pumpAndSettle();
    expect(find.text('Scenarios & Decision Logbook'), findsOneWidget);
  });

  testWidgets('Settings saves office profile and persists theme selection',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_settings_button')));
    await tester.pumpAndSettle();

    expect(find.text('Office Profile & Settings'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('profile_floor_field')), '4th');
    await tester.enterText(
      find.byKey(const Key('profile_primary_exit_field')),
      'Stairwell A',
    );
    await tester.enterText(
      find.byKey(const Key('profile_assembly_point_field')),
      'North Courtyard',
    );
    await tester.ensureVisible(find.byKey(const Key('save_profile_button')));
    await tester.tap(find.byKey(const Key('save_profile_button')));
    await tester.pumpAndSettle();

    expect(find.text('Office profile saved offline.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Floor: 4th'), findsOneWidget);
    expect(find.text('Exit: Stairwell A'), findsOneWidget);
    expect(find.text('Assembly: North Courtyard'), findsOneWidget);
  });

  testWidgets('Dashboard renders readiness KPIs and emergency contact card',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Evacuation Readiness'), findsOneWidget);
    expect(find.text('Profile Details'), findsOneWidget);
    expect(find.text('Saved Records'), findsOneWidget);
    expect(find.text('Critical Rules'), findsOneWidget);
    expect(find.text('Offline Access'), findsOneWidget);
    expect(find.text('Set your office exit plan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open_settings_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('profile_floor_field')),
      '3rd',
    );
    await tester.enterText(
      find.byKey(const Key('profile_primary_exit_field')),
      'East Stairs',
    );
    await tester.enterText(
      find.byKey(const Key('profile_alternate_exit_field')),
      'West Stairs',
    );
    await tester.enterText(
      find.byKey(const Key('profile_assembly_point_field')),
      'South Plaza',
    );
    await tester.enterText(
      find.byKey(const Key('profile_emergency_number_field')),
      '112',
    );
    await tester.ensureVisible(find.byKey(const Key('save_profile_button')));
    await tester.tap(find.byKey(const Key('save_profile_button')));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsWidgets);
    expect(find.text('Alternate: West Stairs'), findsOneWidget);
    expect(find.text('Emergency Contact'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
  });

  testWidgets('Respond tab opens evacuation guide and logs review',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Evacuation Guide'), findsOneWidget);

    await tester.tap(find.text('Respond').last);
    await tester.pumpAndSettle();

    expect(find.text('Emergency Response Guides'), findsOneWidget);
    expect(find.text('Fire & Alarm Evacuation'), findsOneWidget);
    expect(find.text('Heavy Smoke & Low Visibility'), findsOneWidget);

    await tester.ensureVisible(find.text('Fire & Alarm Evacuation'));
    await tester.tap(find.text('Fire & Alarm Evacuation'));
    await tester.pumpAndSettle();

    expect(find.text('Stop work and alert nearby colleagues'), findsOneWidget);

    await tester.tap(find.text('Do'));
    await tester.pumpAndSettle();
    expect(find.text('Recommended Actions'), findsOneWidget);

    await tester.tap(find.text("Don't"));
    await tester.pumpAndSettle();
    expect(find.text('Mistakes to Avoid'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mark_guide_reviewed_button')));
    await tester.pumpAndSettle();
    expect(find.text('Reviewed — Log Again'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1/6 reviewed'), findsOneWidget);
  });

  testWidgets('Exit routes screen renders schematic and route filters',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('view_exit_map_button')));
    await tester.tap(find.byKey(const Key('view_exit_map_button')));
    await tester.pumpAndSettle();

    expect(find.text('Office Exit Routes'), findsOneWidget);
    expect(find.text('Floor Evacuation Schematic'), findsOneWidget);
    expect(find.text('Turn-by-Turn Exit Routes'), findsOneWidget);
    expect(find.text('Primary Route'), findsOneWidget);
    expect(find.text('Alternate Route'), findsOneWidget);
    expect(find.text('Accessible / Refuge'), findsOneWidget);

    await tester.tap(find.byKey(const Key('route_chip_primary')));
    await tester.pumpAndSettle();
    expect(find.text('Highlighted on map'), findsOneWidget);
  });

  testWidgets('Fire safety instructions screen displays RACE, PASS, and classes',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_fire_safety_button')),
    );
    await tester.tap(find.byKey(const Key('open_fire_safety_button')));
    await tester.pumpAndSettle();

    expect(find.text('Fire Safety Instructions'), findsOneWidget);
    expect(find.text('R.A.C.E. Fire Response'), findsOneWidget);
    expect(find.text('P.A.S.S. Extinguisher Steps'), findsOneWidget);
    expect(find.text('Door Check & Smoke Safety'), findsOneWidget);
    expect(find.text('Fire Extinguisher Classes'), findsOneWidget);
  });

  testWidgets('Emergency contacts screen adds and removes a custom contact',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Contacts'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('manage_contacts_button')),
    );
    await tester.tap(find.byKey(const Key('manage_contacts_button')));
    await tester.pumpAndSettle();

    expect(find.text('Quick Emergency Numbers'), findsOneWidget);
    expect(find.text('Fire & Rescue Helpline'), findsOneWidget);
    expect(find.text('Core Safety Roles'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add_contact_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('contact_name_field')),
      'Main Security Desk',
    );
    await tester.enterText(
      find.byKey(const Key('contact_phone_field')),
      'ext. 4010',
    );
    await tester.enterText(
      find.byKey(const Key('contact_role_field')),
      'Ground Lobby',
    );
    await tester.ensureVisible(find.byKey(const Key('save_contact_button')));
    await tester.tap(find.byKey(const Key('save_contact_button')));
    await tester.pumpAndSettle();

    expect(find.text('Main Security Desk'), findsOneWidget);
    expect(find.text('ext. 4010'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Main Security Desk'), findsOneWidget);
  });

  testWidgets('Prepare tab toggles building safety checklist and filters',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Prepare').last);
    await tester.pumpAndSettle();

    expect(find.text('Preparation Checklist'), findsOneWidget);
    expect(find.text('0/16 complete'), findsOneWidget);
    expect(
      find.text('Walk your primary stairwell exit route'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const Key('checklist_toggle_chk-primary-exit')),
    );
    await tester.tap(
      find.byKey(const Key('checklist_toggle_chk-primary-exit')),
    );
    await tester.pumpAndSettle();
    expect(find.text('1/16 complete'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('checklist_filter_routes')),
    );
    await tester.tap(find.byKey(const Key('checklist_filter_routes')));
    await tester.pumpAndSettle();
    expect(find.text('Routes (1/4)'), findsOneWidget);
  });

  testWidgets('Fire alerts screen triggers emergency alert and issues all clear',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_alerts_button')));
    await tester.pumpAndSettle();

    expect(find.text('Fire Emergency Alerts'), findsOneWidget);
    expect(find.text('Scheduled Fire Evacuation Drill'), findsOneWidget);

    await tester.tap(find.byKey(const Key('trigger_fire_alert_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_trigger_emergency_button')));
    await tester.pumpAndSettle();

    expect(find.text('ACTIVE FIRE ALARM — Evacuate Now'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('ACTIVE FIRE ALARM — Evacuate Now'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open_alerts_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('issue_all_clear_button')));
    await tester.pumpAndSettle();

    expect(find.text('All Clear — No Active Fire Alarm'), findsOneWidget);
  });

  testWidgets('Evacuation preparation steps screen toggles phase review state',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Prepare').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('open_prep_steps_card')));
    await tester.tap(find.byKey(const Key('open_prep_steps_card')));
    await tester.pumpAndSettle();

    expect(find.text('Evacuation Preparation Steps'), findsOneWidget);
    expect(find.text('5-Phase Preparation Roadmap'), findsOneWidget);
    expect(find.text('0/5 phases reviewed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('prep_phase_toggle_1')));
    await tester.pumpAndSettle();
    expect(find.text('1/5 phases reviewed'), findsOneWidget);
  });

  testWidgets('Safe exit map switches floors and inspects safety locations',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_safe_exit_map_button')),
    );
    await tester.tap(find.byKey(const Key('open_safe_exit_map_button')));
    await tester.pumpAndSettle();

    expect(find.text('Safe Exit Map'), findsOneWidget);
    expect(find.text('Floor 4 Safe Exit Map'), findsOneWidget);

    await tester.tap(find.byKey(const Key('map_point_aed')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Automated External Defibrillator'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('map_floor_ground')));
    await tester.pumpAndSettle();
    expect(find.text('Ground Level & Assembly Point Map'), findsOneWidget);
    expect(find.text('Assembly Point'), findsWidgets);
  });

  testWidgets('Employee safety guidelines screen searches and acknowledges',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('open_guidelines_card')));
    await tester.tap(find.byKey(const Key('open_guidelines_card')));
    await tester.pumpAndSettle();

    expect(find.text('Employee Safety Guidelines'), findsOneWidget);
    expect(find.text('Workplace Safety Handbook'), findsOneWidget);
    expect(find.text('Evacuation & Alarm Conduct'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('guidelines_search_field')),
      'handrail',
    );
    await tester.pumpAndSettle();
    expect(find.text('Evacuation & Alarm Conduct'), findsOneWidget);
    expect(find.text('First Aid & Medical Readiness'), findsNothing);

    await tester.tap(find.byKey(const Key('acknowledge_guidelines_button')));
    await tester.pumpAndSettle();
    expect(find.text('Acknowledged — Re-confirm'), findsOneWidget);
  });

  testWidgets('Emergency reporting system submits and resolves a report',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('open_reporting_card')));
    await tester.tap(find.byKey(const Key('open_reporting_card')));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Reporting'), findsOneWidget);
    expect(find.text('No incidents reported yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('new_report_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('report_title_field')),
      'Boxes blocking Stairwell A',
    );
    await tester.enterText(
      find.byKey(const Key('report_location_field')),
      '4th Floor North',
    );
    await tester.enterText(
      find.byKey(const Key('report_description_field')),
      'Delivery cartons left inside stairwell landing.',
    );
    await tester.ensureVisible(find.byKey(const Key('submit_report_button')));
    await tester.tap(find.byKey(const Key('submit_report_button')));
    await tester.pumpAndSettle();

    expect(find.text('Boxes blocking Stairwell A'), findsOneWidget);
    expect(find.text('Resolve'), findsOneWidget);

    await tester.tap(find.text('Resolve'));
    await tester.pumpAndSettle();
    expect(find.text('Reopen'), findsOneWidget);
  });

  testWidgets('Evacuation checklist toggles steps and updates progress',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_evac_checklist_button')),
    );
    await tester.tap(find.byKey(const Key('open_evac_checklist_button')));
    await tester.pumpAndSettle();

    expect(find.text('Evacuation Checklist'), findsOneWidget);
    expect(find.text('Live Evacuation Checklist'), findsOneWidget);
    expect(find.text('0/12 steps verified · Use stairs only'), findsOneWidget);

    await tester.tap(find.byKey(const Key('evac_step_evac-stop-work')));
    await tester.pumpAndSettle();
    expect(find.text('1/12 steps verified · Use stairs only'), findsOneWidget);
  });

  testWidgets('Assembly points screen filters zones and saves default point',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_assembly_points_button')),
    );
    await tester.tap(find.byKey(const Key('open_assembly_points_button')));
    await tester.pumpAndSettle();

    expect(find.text('Assembly Point Locations'), findsOneWidget);
    expect(find.text('Campus Muster Zone Map'), findsOneWidget);
    expect(find.text('Zone A · North Courtyard Flagpole'), findsOneWidget);

    await tester.tap(find.byKey(const Key('assembly_filter_covered')));
    await tester.pumpAndSettle();
    expect(find.text('Zone C · South Covered Pavilion'), findsOneWidget);
    expect(find.text('Zone A · North Courtyard Flagpole'), findsNothing);

    await tester.tap(find.byKey(const Key('set_assembly_zone-c')));
    await tester.pumpAndSettle();
    expect(find.text('My Assembly Point'), findsOneWidget);
  });

  testWidgets('First-aid safety screen renders DR. ABC and filters topics',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_first_aid_dashboard_card')),
    );
    await tester.tap(find.byKey(const Key('open_first_aid_dashboard_card')));
    await tester.pumpAndSettle();

    expect(find.text('First-Aid Safety Info'), findsOneWidget);
    expect(find.text('DR. ABC Primary Survey'), findsOneWidget);
    expect(find.text('Minor & Major Burns'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('first_aid_search_field')),
      'choking',
    );
    await tester.pumpAndSettle();
    expect(find.text('Choking (Conscious Adult)'), findsOneWidget);
    expect(find.text('Minor & Major Burns'), findsNothing);
  });

  testWidgets('Emergency announcement panel publishes a new broadcast',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Announcement Panel'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('open_announcements_button')),
    );
    await tester.tap(find.byKey(const Key('open_announcements_button')));
    await tester.pumpAndSettle();

    expect(find.text('Announcement Panel'), findsOneWidget);
    expect(
      find.text('Quarterly Evacuation Drill — Friday 10:00 AM'),
      findsWidgets,
    );

    await tester.tap(find.byKey(const Key('new_announcement_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('announcement_title_field')),
      'Use Stairwell B Today',
    );
    await tester.enterText(
      find.byKey(const Key('announcement_message_field')),
      'West corridor maintenance between 2 PM and 4 PM.',
    );
    await tester.ensureVisible(
      find.byKey(const Key('publish_announcement_button')),
    );
    await tester.tap(find.byKey(const Key('publish_announcement_button')));
    await tester.pumpAndSettle();

    expect(find.text('Use Stairwell B Today'), findsWidgets);
  });

  testWidgets('Employee evacuation status updates roll call counts',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.text('Employee Evacuation Status'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('open_employee_status_card')),
    );
    await tester.tap(find.byKey(const Key('open_employee_status_card')));
    await tester.pumpAndSettle();

    expect(find.text('Headcount & Roll Call'), findsOneWidget);
    expect(find.text('2 of 5 employees marked Safe'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('emp_status_emp-5_safe')),
    );
    await tester.tap(find.byKey(const Key('emp_status_emp-5_safe')));
    await tester.pumpAndSettle();

    expect(find.text('3 of 5 employees marked Safe'), findsOneWidget);
  });

  testWidgets('Safety training section answers quiz and completes a module',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_safety_training_card')),
    );
    await tester.tap(find.byKey(const Key('open_safety_training_card')));
    await tester.pumpAndSettle();

    expect(find.text('Safety Training'), findsOneWidget);
    expect(find.text('Office Safety Training Hub'), findsOneWidget);
    expect(find.text('0 of 5 modules completed · ~21 min total'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('quiz_mod-fire-evac_opt_1')),
    );
    await tester.tap(find.byKey(const Key('quiz_mod-fire-evac_opt_1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct!'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('complete_training_mod-fire-evac')),
    );
    await tester.tap(
      find.byKey(const Key('complete_training_mod-fire-evac')),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 of 5 modules completed · ~21 min total'), findsOneWidget);
  });

  testWidgets('Evacuation procedures stepper navigates steps and types',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_procedures_button')),
    );
    await tester.tap(find.byKey(const Key('open_procedures_button')));
    await tester.pumpAndSettle();

    expect(find.text('Evacuation Procedures'), findsOneWidget);
    expect(find.text('Step 1 of 6'), findsOneWidget);
    expect(find.text('Stop Work & Alert Nearby People'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('proc_next_button')));
    await tester.tap(find.byKey(const Key('proc_next_button')));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 6'), findsOneWidget);
    expect(find.text('Check Closed Doors for Heat'), findsOneWidget);

    await tester.tap(find.byKey(const Key('proc_type_smoke')));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);
    expect(find.text('Drop Low Below the Smoke Layer'), findsOneWidget);
  });

  testWidgets('Safety awareness quiz scores answer and advances question',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_safety_quiz_button')),
    );
    await tester.tap(find.byKey(const Key('open_safety_quiz_button')));
    await tester.pumpAndSettle();

    expect(find.text('Safety Awareness Quiz'), findsOneWidget);
    expect(find.text('Question 1 of 8'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz_option_1')));
    await tester.pumpAndSettle();
    expect(find.text('Score: 1'), findsOneWidget);
    expect(find.textContaining('Correct!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz_next_button')));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 8'), findsOneWidget);
  });

  testWidgets('Emergency history record filters and adds a new event',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_emergency_history_dashboard_card')),
    );
    await tester.tap(
      find.byKey(const Key('open_emergency_history_dashboard_card')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Emergency History Record'), findsOneWidget);
    expect(
      find.text('Q4 Full-Building Fire Evacuation Drill'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('add_history_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('history_title_field')),
      'Floor 3 Fire Drill',
    );
    await tester.enterText(
      find.byKey(const Key('history_location_field')),
      'Floor 3 → Zone A',
    );
    await tester.enterText(
      find.byKey(const Key('history_duration_field')),
      '5',
    );
    await tester.enterText(
      find.byKey(const Key('history_evacuees_field')),
      '64',
    );
    await tester.ensureVisible(find.byKey(const Key('save_history_button')));
    await tester.tap(find.byKey(const Key('save_history_button')));
    await tester.pumpAndSettle();

    expect(find.text('Floor 3 Fire Drill'), findsOneWidget);
    expect(find.text('64 evacuees'), findsOneWidget);
  });

  testWidgets('Evacuation progress tracker toggles phase milestones',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_progress_tracker_card')),
    );
    await tester.tap(find.byKey(const Key('open_progress_tracker_card')));
    await tester.pumpAndSettle();

    expect(find.text('Evacuation Progress Tracker'), findsOneWidget);
    expect(find.text('Evacuation Phase Milestones'), findsOneWidget);
    expect(find.text('0/5 verified'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('tracker_milestone_ms-alarm')),
    );
    await tester.tap(find.byKey(const Key('tracker_milestone_ms-alarm')));
    await tester.pumpAndSettle();

    expect(find.text('1/5 verified'), findsOneWidget);
  });

  testWidgets('Accessibility support filters instructions and checks buddy list',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('open_accessibility_support_card')),
    );
    await tester.tap(find.byKey(const Key('open_accessibility_support_card')));
    await tester.pumpAndSettle();

    expect(find.text('Accessibility Support'), findsOneWidget);
    expect(find.text('Inclusive Evacuation Support'), findsOneWidget);
    expect(
      find.text('Mobility Impairments & Wheelchair Users'),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const Key('support_filter_hearing')),
    );
    await tester.tap(find.byKey(const Key('support_filter_hearing')));
    await tester.pumpAndSettle();
    expect(find.text('Deaf & Hard-of-Hearing Support'), findsOneWidget);
    expect(
      find.text('Mobility Impairments & Wheelchair Users'),
      findsNothing,
    );

    await tester.ensureVisible(
      find.byKey(const Key('buddy_check_buddy-primary')),
    );
    await tester.tap(find.byKey(const Key('buddy_check_buddy-primary')));
    await tester.pumpAndSettle();
    expect(find.text('1/4 checked'), findsOneWidget);
  });

  testWidgets('Adaptive shell switches cleanly between mobile and tablet',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();

    // Phone viewport (390x844) -> bottom NavigationBar
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('adaptive_navigation_bar')), findsOneWidget);
    expect(find.byKey(const Key('adaptive_navigation_rail')), findsNothing);
    expect(find.byKey(const Key('mobile_jump_map')), findsOneWidget);

    await tester.tap(find.byKey(const Key('mobile_jump_map')));
    await tester.pumpAndSettle();
    expect(find.text('Office Exit Routes'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tablet viewport (1024x768) -> side NavigationRail
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('adaptive_navigation_rail')), findsOneWidget);
    expect(find.byKey(const Key('adaptive_navigation_bar')), findsNothing);
  });

  testWidgets('Safety Management System lists and searches all modules',
      (WidgetTester tester) async {
    final storage = InMemoryLocalStorageService();
    await tester.pumpWidget(OfficeExitApp(storage: storage));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_safety_management_button')));
    await tester.pumpAndSettle();

    expect(find.text('Safety Management System'), findsOneWidget);
    expect(find.text('Office Safety Command Center'), findsOneWidget);
    expect(find.text('All Safety Modules'), findsOneWidget);
    expect(find.text('21 shown'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('sys_modules_search_field')),
    );
    await tester.enterText(
      find.byKey(const Key('sys_modules_search_field')),
      'assembly',
    );
    await tester.pumpAndSettle();
    expect(find.text('Assembly Point Locations'), findsOneWidget);
    expect(find.text('1 shown'), findsOneWidget);
  });
}

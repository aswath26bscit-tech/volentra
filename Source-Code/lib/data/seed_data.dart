import '../models/checklist_item.dart';
import '../models/response_guide.dart';
import '../models/scenario.dart';

/// Pre-seeded offline-first safety content for Office Exit.
class SeedData {
  const SeedData._();

  static const List<ChecklistItem> checklistItems = <ChecklistItem>[
    // Routes
    ChecklistItem(
      id: 'chk-primary-exit',
      category: ChecklistCategory.routes,
      title: 'Walk your primary stairwell exit route',
      description:
          'Physically walk from your desk to the nearest exit stairwell so you know every turn without relying on signs alone.',
      priority: SafetyPriority.critical,
    ),
    ChecklistItem(
      id: 'chk-alt-exit',
      category: ChecklistCategory.routes,
      title: 'Verify an alternate stairwell exit',
      description:
          'Confirm a second route in the opposite direction in case your primary corridor or stairwell is blocked by smoke.',
      priority: SafetyPriority.critical,
    ),
    ChecklistItem(
      id: 'chk-corridors-clear',
      category: ChecklistCategory.routes,
      title: 'Confirm hallways and exit doors are clear',
      description:
          'Check that boxes, carts, cables, or furniture are not obstructing corridors, fire doors, or stairwell landings.',
      priority: SafetyPriority.high,
    ),
    ChecklistItem(
      id: 'chk-assembly-point',
      category: ChecklistCategory.routes,
      title: 'Locate your outdoor assembly point',
      description:
          'Identify the designated safe gathering zone clear of building facades, glass, and emergency vehicle fire lanes.',
      priority: SafetyPriority.critical,
    ),

    // Emergency Kit
    ChecklistItem(
      id: 'chk-first-aid',
      category: ChecklistCategory.kit,
      title: 'Check floor first-aid kit & AED location',
      description:
          'Verify where the nearest first-aid station and Automated External Defibrillator (AED) are mounted on your floor.',
      priority: SafetyPriority.critical,
    ),
    ChecklistItem(
      id: 'chk-flashlight',
      category: ChecklistCategory.kit,
      title: 'Keep a flashlight or backup light handy',
      description:
          'Store a small flashlight or charged portable battery at your workstation for sudden power outages.',
      priority: SafetyPriority.high,
    ),
    ChecklistItem(
      id: 'chk-extinguishers',
      category: ChecklistCategory.kit,
      title: 'Spot nearest fire extinguisher & check gauge',
      description:
          'Confirm the extinguisher pin is intact, signage is visible, and the pressure needle sits inside the green zone.',
      priority: SafetyPriority.high,
    ),
    ChecklistItem(
      id: 'chk-go-bag',
      category: ChecklistCategory.kit,
      title: 'Prepare essential desk grab items',
      description:
          'Keep critical essentials (ID badge, prescription glasses, small medication pouch) easy to grab — never delay exit for bags.',
      priority: SafetyPriority.normal,
    ),

    // Contacts
    ChecklistItem(
      id: 'chk-emergency-num',
      category: ChecklistCategory.contacts,
      title: 'Save local emergency & security desk numbers',
      description:
          'Record your building security desk and local emergency dispatch number inside Office Profile and Emergency Contacts.',
      priority: SafetyPriority.critical,
    ),
    ChecklistItem(
      id: 'chk-warden-contact',
      category: ChecklistCategory.contacts,
      title: 'Record your floor warden name & extension',
      description:
          'Know who leads headcount and evacuation coordination on your floor during drills and real alarms.',
      priority: SafetyPriority.high,
    ),
    ChecklistItem(
      id: 'chk-alarm-pull',
      category: ChecklistCategory.contacts,
      title: 'Locate the nearest manual fire alarm pull station',
      description:
          'Verify the closest red pull station along your normal exit path so you can trigger an alarm immediately if needed.',
      priority: SafetyPriority.critical,
    ),
    ChecklistItem(
      id: 'chk-out-of-area',
      category: ChecklistCategory.contacts,
      title: 'Set an out-of-area check-in contact',
      description:
          'Save a trusted personal contact in case local phone networks are congested after a major incident.',
      priority: SafetyPriority.normal,
    ),

    // Roles
    ChecklistItem(
      id: 'chk-mobility-buddy',
      category: ChecklistCategory.roles,
      title: 'Confirm buddy support for mobility assistance',
      description:
          'Make sure colleagues or visitors requiring mobility, vision, or hearing support have an assigned evacuation buddy.',
      priority: SafetyPriority.critical,
    ),
    ChecklistItem(
      id: 'chk-refuge-area',
      category: ChecklistCategory.roles,
      title: 'Identify the nearest Area of Refuge',
      description:
          'Verify the fire-rated stairwell landing and intercom panel used when step-free emergency evacuation is needed.',
      priority: SafetyPriority.high,
    ),
    ChecklistItem(
      id: 'chk-drill-participation',
      category: ChecklistCategory.roles,
      title: 'Complete the latest office evacuation drill',
      description:
          'Participate in scheduled drills and note any crowded doorways, hard-to-hear alarms, or unclear signage.',
      priority: SafetyPriority.high,
    ),
    ChecklistItem(
      id: 'chk-sign-off',
      category: ChecklistCategory.roles,
      title: 'Review official posted floor evacuation map',
      description:
          'Compare your saved Office Exit profile against the building\'s official posted emergency placard on your floor.',
      priority: SafetyPriority.normal,
    ),
  ];

  static const List<ResponseGuide> responseGuides = <ResponseGuide>[
    ResponseGuide(
      id: 'guide-fire',
      hazardType: 'Fire',
      title: 'Fire & Alarm Evacuation',
      summary:
          'Immediate step-by-step evacuation actions when a fire alarm sounds or active flames are spotted in the office.',
      severity: GuideSeverity.critical,
      steps: <ResponseStep>[
        ResponseStep(
          order: 1,
          title: 'Stop work and alert nearby colleagues',
          instruction:
              'Leave laptops, bags, and non-essential items behind. Activate the nearest manual pull station if the alarm is not yet ringing.',
          isCritical: true,
        ),
        ResponseStep(
          order: 2,
          title: 'Check doors for heat before opening',
          instruction:
              'Use the back of your hand on the door and handle. If hot or smoke seeps through, keep it closed and use your alternate exit route.',
          isCritical: true,
        ),
        ResponseStep(
          order: 3,
          title: 'Evacuate using stairwells only',
          instruction:
              'Move briskly in a single file holding the handrail. Close fire doors behind you without locking them to slow smoke spread.',
          isCritical: true,
        ),
        ResponseStep(
          order: 4,
          title: 'Go straight to the assembly point',
          instruction:
              'Move well clear of the building entrance and fire lanes so emergency vehicles have unobstructed access.',
        ),
        ResponseStep(
          order: 5,
          title: 'Check in with your floor warden',
          instruction:
              'Report your presence and share the last known location of anyone missing, injured, or waiting in an area of refuge.',
        ),
      ],
      doList: <String>[
        'Follow illuminated EXIT signs and floor warden directions.',
        'Close doors behind you as you leave to contain heat and smoke.',
        'Assist visitors or colleagues unfamiliar with the exit route.',
        'Stay at the assembly point until official all-clear is given.',
      ],
      dontList: <String>[
        'Never use elevators or lifts during a fire alarm.',
        'Never return to your desk for coats, keys, laptops, or phones.',
        'Never open a door that feels hot to the touch.',
        'Never re-enter the building until emergency responders clear it.',
      ],
    ),
    ResponseGuide(
      id: 'guide-smoke',
      hazardType: 'Smoke',
      title: 'Heavy Smoke & Low Visibility',
      summary:
          'How to protect your breathing and navigate safely when smoke fills corridors or stairwells.',
      severity: GuideSeverity.critical,
      steps: <ResponseStep>[
        ResponseStep(
          order: 1,
          title: 'Drop low beneath the smoke layer',
          instruction:
              'Heat and toxic gases rise toward the ceiling. Stay on hands and knees where the air is cooler and clearer.',
          isCritical: true,
        ),
        ResponseStep(
          order: 2,
          title: 'Cover your nose and mouth',
          instruction:
              'Breathe through a dry or slightly damp cloth if available and take short, shallow breaths.',
        ),
        ResponseStep(
          order: 3,
          title: 'Switch to an alternate smoke-free exit',
          instruction:
              'If a stairwell fills with smoke, turn back immediately, close the door, and move toward your alternate stairwell.',
          isCritical: true,
        ),
        ResponseStep(
          order: 4,
          title: 'Shelter and seal if all exits are blocked',
          instruction:
              'Enter an enclosed room with a window, close the door, and block gaps along the bottom with coats or towels.',
          isCritical: true,
        ),
        ResponseStep(
          order: 5,
          title: 'Call emergency services and signal location',
          instruction:
              'Give your exact floor, room number, and headcount. Wave a bright cloth or flashlight near the window without breaking sealed glass.',
        ),
      ],
      doList: <String>[
        'Keep one hand on the wall to maintain orientation in low visibility.',
        'Stay low near floor level where visibility and air quality are better.',
        'Keep doors closed between you and the smoke source.',
        'Share exact floor and room details when calling for rescue.',
      ],
      dontList: <String>[
        'Never walk upright through dense or dark smoke.',
        'Never push through a smoke-filled stairwell hoping it clears lower down.',
        'Never break exterior glass unnecessarily — drafts pull smoke toward you.',
        'Never hide silently in washrooms or locked storage closets.',
      ],
    ),
    ResponseGuide(
      id: 'guide-earthquake',
      hazardType: 'Earthquake',
      title: 'Earthquake — Drop, Cover & Evacuate',
      summary:
          'Safe protective positioning during shaking and controlled stairwell evacuation once movement stops.',
      severity: GuideSeverity.high,
      steps: <ResponseStep>[
        ResponseStep(
          order: 1,
          title: 'Drop, Cover, and Hold On',
          instruction:
              'Drop to your hands and knees, take cover under a sturdy desk away from windows, and protect your head and neck.',
          isCritical: true,
        ),
        ResponseStep(
          order: 2,
          title: 'Wait until shaking stops completely',
          instruction:
              'Stay inside your shelter position. Most injuries occur when people try to run during active shaking.',
        ),
        ResponseStep(
          order: 3,
          title: 'Check for immediate hazards',
          instruction:
              'Look out for broken glass, fallen ceiling panels, exposed wiring, or gas odors before moving.',
        ),
        ResponseStep(
          order: 4,
          title: 'Evacuate calmly via inspected stairwells',
          instruction:
              'Put on sturdy shoes if at hand and proceed to the open assembly point away from building facades and power lines.',
          isCritical: true,
        ),
        ResponseStep(
          order: 5,
          title: 'Prepare for aftershocks',
          instruction:
              'Stay in the open area, keep mobile lines clear for emergencies, and await structural safety confirmation.',
        ),
      ],
      doList: <String>[
        'Stay away from exterior glass walls, tall cabinets, and overhead lights.',
        'Expect fire alarms or sprinklers to activate during strong shaking.',
        'Move clear of facades, trees, and utility poles at the assembly area.',
        'Use text messages to check in if voice networks are congested.',
      ],
      dontList: <String>[
        'Never run toward exits or stand in doorways during active shaking.',
        'Never use elevators after an earthquake — shafts may be damaged.',
        'Never light matches, lighters, or flip damaged electrical switches.',
        'Never re-enter until engineers or authorities clear the structure.',
      ],
    ),
    ResponseGuide(
      id: 'guide-medical',
      hazardType: 'Medical',
      title: 'Medical Emergency & Assisted Clear',
      summary:
          'Coordinate urgent first aid and keep exit pathways unobstructed while guiding emergency responders.',
      severity: GuideSeverity.high,
      steps: <ResponseStep>[
        ResponseStep(
          order: 1,
          title: 'Ensure the scene is safe',
          instruction:
              'Do not approach electrical, chemical, or smoke hazards. Move bystanders back to give the person space and airflow.',
          isCritical: true,
        ),
        ResponseStep(
          order: 2,
          title: 'Call your local emergency number immediately',
          instruction:
              'State the building address, floor, zone, patient status, and any known allergies or hazards clearly.',
          isCritical: true,
        ),
        ResponseStep(
          order: 3,
          title: 'Assign a runner to retrieve aid and guide EMTs',
          instruction:
              'Send one colleague for the AED / first-aid kit and another to wait at the ground lobby entrance to escort responders.',
        ),
        ResponseStep(
          order: 4,
          title: 'Provide comfort within your training',
          instruction:
              'Keep the person calm, follow dispatcher instructions, and avoid moving them unless facing an immediate life threat.',
        ),
        ResponseStep(
          order: 5,
          title: 'Document time and hand off cleanly',
          instruction:
              'Note symptom onset, actions taken, and hand over details directly to paramedics and building security.',
        ),
      ],
      doList: <String>[
        'Keep corridors and elevator lobbies clear for medical stretchers.',
        'Put the caller on speakerphone so dispatcher guidance can be followed.',
        'Know where the nearest AED and first-aid station sit on your floor.',
        'Protect the person\'s privacy and keep non-assisting crowds back.',
      ],
      dontList: <String>[
        'Never move a person with suspected neck, spine, or head trauma unless danger is imminent.',
        'Never give food, water, or unprescribed medication.',
        'Never leave an unresponsive person unattended while searching for help.',
        'Never block emergency vehicle access doors or ramps.',
      ],
    ),
    ResponseGuide(
      id: 'guide-mobility',
      hazardType: 'Mobility Support',
      title: 'Mobility & Accessibility Support',
      summary:
          'Inclusive evacuation procedures for colleagues or visitors who need mobility, vision, or hearing assistance.',
      severity: GuideSeverity.high,
      steps: <ResponseStep>[
        ResponseStep(
          order: 1,
          title: 'Check in with your assigned buddy',
          instruction:
              'Confirm needs calmly using clear speech, visual cues, or written text. Always ask before touching mobility aids.',
        ),
        ResponseStep(
          order: 2,
          title: 'Verify if the route is step-free or requires refuge',
          instruction:
              'On upper floors, move toward the nearest designated Area of Refuge or fire-rated stairwell landing.',
          isCritical: true,
        ),
        ResponseStep(
          order: 3,
          title: 'Alert the floor warden and emergency desk',
          instruction:
              'Use the refuge intercom or emergency phone to report the exact stairwell, floor, and number of people waiting.',
          isCritical: true,
        ),
        ResponseStep(
          order: 4,
          title: 'Stay together until relieved by responders',
          instruction:
              'Remain calm inside the protected stairwell landing with the fire door closed unless danger reaches the landing.',
        ),
        ResponseStep(
          order: 5,
          title: 'Reunite at the accessible assembly area',
          instruction:
              'Keep wheelchairs, canes, and medical devices with the person whenever safely possible and confirm check-in.',
        ),
      ],
      doList: <String>[
        'Ask the person directly how best to assist them.',
        'Use visual alerts or a tap on the shoulder for colleagues with hearing loss.',
        'Keep the refuge landing clear so other evacuees can still descend.',
        'Report exact stairwell names (e.g. Stairwell A, Floor 4) to responders.',
      ],
      dontList: <String>[
        'Never force an untrained carry down crowded stairs.',
        'Never separate someone from essential mobility equipment unnecessarily.',
        'Never use standard passenger elevators during a fire alarm.',
        'Never leave someone in an area of refuge without notifying responders.',
      ],
    ),
    ResponseGuide(
      id: 'guide-power-outage',
      hazardType: 'Power & Security',
      title: 'Power Outage & Controlled Exit',
      summary:
          'Maintain calm visibility and exit safely during sudden power failures or security-directed evacuations.',
      severity: GuideSeverity.moderate,
      steps: <ResponseStep>[
        ResponseStep(
          order: 1,
          title: 'Stay seated briefly for emergency lights',
          instruction:
              'Backup lighting takes a few seconds to illuminate corridors. Stay calm and avoid rushing in sudden darkness.',
        ),
        ResponseStep(
          order: 2,
          title: 'Use your phone light only as needed',
          instruction:
              'Keep screen brightness modest to conserve battery in case the outage lasts or you need to place an emergency call.',
        ),
        ResponseStep(
          order: 3,
          title: 'Wait for warden guidance or alarm instruction',
          instruction:
              'Only evacuate if instructed, if an alarm sounds, or if you notice smoke, heat, or structural hazards.',
        ),
        ResponseStep(
          order: 4,
          title: 'Follow stairwell handrails calmly',
          instruction:
              'Watch your step on landings, hold the handrail, and keep voices calm so instructions can be heard clearly.',
        ),
        ResponseStep(
          order: 5,
          title: 'Confirm exit doors release safely',
          instruction:
              'Most fail-safe maglocks unlock automatically on outage; if a door resists, report it immediately and use the alternate exit.',
        ),
      ],
      doList: <String>[
        'Keep walkways around your desk clear of bags and charging cables.',
        'Check on coworkers in windowless meeting rooms or restrooms.',
        'Save battery by closing unused apps during extended outages.',
        'Listen closely for intercom, warden, or security announcements.',
      ],
      dontList: <String>[
        'Never enter or hold open an elevator during unstable power.',
        'Never unplug or tamper with emergency lighting or backup panels.',
        'Never run down dimly lit stairwells.',
        'Never use open flames or lighters for illumination indoors.',
      ],
    ),
  ];

  static const List<EvacuationScenario> scenarios = <EvacuationScenario>[];
}

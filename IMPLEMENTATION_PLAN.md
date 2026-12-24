# Implementation Plan — Office Exit

> **Working folder:** `Source-Code/` (all Flutter commands run from there)
> **Package name (default):** `office_exit` (`com.example.office_exit`)
> **Platforms:** Android & Web (Chrome preview on `--web-port=8080`)
> **Mode:** Offline-first, no login required

---

## 1. Goal

Restated from the **Statement** and **Outcome**:

Poor awareness and unclear instructions increase risks during office evacuations. **Office Exit** gives office occupants a single offline-first mobile guide that explains **what to prepare**, **how to respond** during emergencies, and **which safety steps matter most** — helping users make informed choices in realistic scenarios and retain a persistent personal record of their preparation, reviewed guides, and decisions.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Items (4 tabs, Material 3 `NavigationBar`)

1. **Home** — `DashboardScreen`: Readiness score summary, top critical safety steps, quick scenario launcher, and recent decision/learning activity.
2. **Prepare** — `PrepareScreen`: Filterable pre-evacuation checklist (`Routes`, `Kit`, `Contacts`, `Roles`) with priority indicators and persistent completion state.
3. **Respond** — `RespondScreen`: Emergency response guide library (`Fire`, `Smoke`, `Earthquake`, `Medical`, `Mobility Support`) with severity badges and review status.
4. **Decisions** — `DecisionsScreen`: Interactive evacuation scenario picker paired with the user's persistent logbook of decisions, reviewed guides, and timestamps.

### Secondary Pushed Screens (not in bottom bar)

- **Guide Detail** — `GuideDetailScreen`: Full ordered action steps, highlighted critical steps, `Do / Don't` segmented toggle, and a **Mark Reviewed** button that records a learning entry.
- **Scenario Runner** — `ScenarioRunnerScreen`: Single-screen situational prompt with branching choices, instant safety rationale + risk rating, and automatic save to the Decisions logbook.
- **Office Profile & Settings** — `SettingsScreen`: Configurable office details (floor, zone, primary/alternate exit, assembly point, floor warden, local emergency number), theme selector (`System` / `Light` / `Dark`), and local-data reset confirmation.

---

## 3. Data Model & Offline-First Persistence

All data lives locally on the device using **`shared_preferences`** (JSON-encoded strings) wrapped behind an abstract `LocalStorageService` repository so unit and widget tests can inject an in-memory fake. Read-only seed content is compiled into `lib/data/seed_data.dart` so the app works immediately offline with zero network calls or accounts.

### Models (`lib/models/`)

- **`ChecklistItem`**: `id`, `category` (`routes` | `kit` | `contacts` | `roles`), `title`, `description`, `priority` (`critical` | `high` | `normal`), `isCompleted`, `updatedAt`.
- **`ResponseGuide`**: `id`, `hazardType`, `title`, `summary`, `severity` (`critical` | `high` | `moderate`), `steps` (`List<ResponseStep>`), `doList`, `dontList`, `lastReviewedAt`.
- **`ResponseStep`**: `order`, `title`, `instruction`, `isCritical`.
- **`EvacuationScenario`**: `id`, `title`, `context`, `hazardType`, `options` (`List<ScenarioOption>`).
- **`ScenarioOption`**: `id`, `label`, `isRecommended`, `riskLevel` (`low` | `medium` | `high`), `feedback`.
- **`DecisionRecord`**: `id`, `type` (`scenario` | `guideReviewed` | `checklistMilestone`), `refId`, `title`, `selectedOption`, `outcomeNote`, `wasRecommended`, `recordedAt`.
- **`OfficeProfile`**: `floor`, `zone`, `primaryExit`, `alternateExit`, `assemblyPoint`, `floorWarden`, `emergencyNumber`, `themeMode` (`system` | `light` | `dark`).

### Persistence Keys (`SharedPreferences`)

- `office_exit_checklist_state_v1` — completion map (`id -> {isCompleted, updatedAt}`) merged onto seed items so future content updates stay safe.
- `office_exit_reviewed_guides_v1` — map (`guideId -> isoTimestamp`).
- `office_exit_decisions_v1` — JSON list of `DecisionRecord` entries (newest first).
- `office_exit_profile_v1` — JSON object for `OfficeProfile`.

### State Management

Built-in Flutter **`ChangeNotifier`** (`AppController`) provided via `InheritedNotifier` (`AppScope`) — lightweight, zero extra state-management dependencies, easy to test, and works identically on Android and Web.

---

## 4. Theme & `lib/` File Structure

### Material 3 Theme (Light + Dark)

- **Seed / Primary:** Deep Safety Teal `#0F766E` (calm, authoritative, high contrast)
- **Secondary / Accent:** Safety Amber `#D97706` (highlights critical priorities and warnings)
- **Error / Alert:** Emergency Crimson `#DC2626` (reserved strictly for critical "Don't" rules and high-risk feedback)
- **Light surfaces:** Crisp off-white canvas `#F8FAFC`, elevated white cards `#FFFFFF`, slate text `#0F172A`
- **Dark surfaces:** Deep slate canvas `#0F172A`, elevated cards `#1E293B`, light slate text `#F1F5F9`
- **Geometry & Accessibility:** `useMaterial3: true`, rounded `16px` cards, `12px` chips/buttons, minimum `48dp` touch targets, `≥ 4.5:1` contrast, dynamic theme switching (`System` / `Light` / `Dark`).

### Folder-by-Folder Structure (`Source-Code/lib/`)

```text
Source-Code/lib/
├── main.dart                         # App entry point, initializes storage + controller
├── app.dart                          # MaterialApp, light/dark themes, AppScope root
├── theme/
│   └── app_theme.dart                # Material 3 ColorScheme, text theme, component themes
├── models/
│   ├── checklist_item.dart           # ChecklistItem & ChecklistCategory / Priority enums
│   ├── response_guide.dart           # ResponseGuide & ResponseStep models
│   ├── scenario.dart                 # EvacuationScenario & ScenarioOption models
│   ├── decision_record.dart          # DecisionRecord & DecisionType enum
│   └── office_profile.dart           # OfficeProfile & ThemePreference
├── data/
│   └── seed_data.dart                # Pre-seeded offline checklists, guides, and scenarios
├── services/
│   ├── local_storage_service.dart    # Abstract persistence contract + SharedPreferences impl
│   └── readiness_calculator.dart     # Pure helper computing weighted readiness score
├── state/
│   ├── app_controller.dart           # ChangeNotifier orchestrating state + persistence
│   └── app_scope.dart                # InheritedNotifier accessor for widgets
├── screens/
│   ├── app_shell.dart                # Scaffold with Material 3 4-tab NavigationBar
│   ├── dashboard_screen.dart         # Home / readiness overview & top safety priorities
│   ├── prepare_screen.dart           # Categorized pre-evacuation checklist
│   ├── respond_screen.dart           # Emergency response guide catalog
│   ├── guide_detail_screen.dart      # Ordered steps, Do/Don't toggle, mark reviewed
│   ├── decisions_screen.dart         # Scenario launcher + persistent decision logbook
│   ├── scenario_runner_screen.dart   # Interactive scenario choice & feedback screen
│   └── settings_screen.dart          # Office profile editor, theme mode, reset data
└── widgets/
    ├── readiness_ring_card.dart      # Circular/linear readiness indicator + breakdown
    ├── priority_badge.dart           # Reusable critical/high/normal semantic chip
    ├── section_header.dart           # Consistent section heading + action slot
    ├── decision_record_tile.dart     # Logbook row with icon, timestamp, outcome badge
    └── empty_state_view.dart         # Friendly offline/empty placeholder widget
```

Corresponding tests under `Source-Code/test/`:
- `readiness_calculator_test.dart`
- `app_controller_test.dart`
- `widget_navigation_test.dart`
- `prepare_and_decisions_test.dart`

---

## 5. Milestones (M1 – M6) & Screenshot Mapping

Each milestone is a single working, commit-ready increment producing 1 checkpoint (2 commits: primary + `docs(changelog)`).

| Milestone | Scope / Deliverable | Verification | Screenshot |
| --- | --- | --- | --- |
| **M1** | Material 3 light/dark `AppTheme`, core models, `AppScope`/`AppController` wiring, `AppShell` with 4-tab `NavigationBar`, and placeholder tab views. | `flutter analyze` + `flutter test` | `assets/screenshots/01-app-shell.png` |
| **M2** | `DashboardScreen` (readiness ring, critical safety priorities, quick actions, recent activity) + `SettingsScreen` (office profile fields + light/dark/system toggle persisted locally). | `flutter analyze` + `flutter test` | `assets/screenshots/02-dashboard-profile.png` |
| **M3** | `PrepareScreen` with `seed_data.dart` checklist items, category filter chips, priority badges, persistent toggles, milestone logging, and live readiness score update. | `flutter analyze` + `flutter test` | `assets/screenshots/03-prepare-checklist.png` |
| **M4** | `RespondScreen` hazard catalog + `GuideDetailScreen` with ordered steps, critical highlights, `Do / Don't` segmented view, and "Mark Reviewed" action recorded in history. | `flutter analyze` + `flutter test` | `assets/screenshots/04-respond-guide.png` |
| **M5** | `DecisionsScreen` + `ScenarioRunnerScreen` with branching evacuation scenarios, instant risk/safety feedback, persistent filterable logbook, and delete/clear confirmation. | `flutter analyze` + `flutter test` | `assets/screenshots/05-decisions-scenario.png` |
| **M6** | UX polish, empty states, snackbar feedback, disclaimer banner, dark-mode contrast review, reset-data safety dialog, and full unit + widget test suite. | `flutter analyze` + `flutter test` | `assets/screenshots/06-dark-mode-polished.png` |

---

## 6. Verification Protocol (Per Milestone)

1. Run from `Source-Code/`:
   - `flutter analyze` → must pass with **0 errors** (fix any warnings introduced).
   - `flutter test` → all unit and widget tests must pass.
   - Paste real command output into the checkpoint summary.
2. Launch `flutter run -d chrome --web-port=8080`, maximize Chrome, capture the milestone screenshot to `assets/screenshots/NN-short-name.png`, and reference it in that checkpoint's `CHANGELOG.md` entry. If capture fails, record `"screenshot not captured"`.
3. List changed files, ask `"Commit these files?"` with a suggested message, wait for approval, then run the two-commit workflow via `commit-progression-changelog-builder`.

---

## 7. Risks & Open Questions

1. **Missing local tools (blocker for Steps 3–5):** Step 1 found `flutter`, `python`, `adb`, and a working `opencode` binary are missing or broken on this machine. Flutter SDK + Android SDK (and `python` for `update_changelog.py`) are required before scaffolding, testing, capturing Chrome screenshots, or building APK/AAB artifacts.
2. **Remote push connectivity:** `git push -u origin main` previously failed with `Recv failure: Connection was reset`. Two commits (`7158e5e`, `51ace1b`) are currently ahead of `origin/main` locally.
3. **Repo / `Template:` confirmation:** `Template:` in `PROMPT.md` still has the placeholder text; confirm whether to keep building directly inside `c:\CppProjects\Common-Template` or target a separate repository.
4. **Package ID & app slug:** Confirm whether `office_exit` / `com.example.office_exit` is acceptable or if you want a custom organization ID.
5. **Emergency content disclaimer:** Built-in evacuation guidance is for awareness/training and does not replace a building's official emergency plan; the app includes a short notice and lets users configure their local emergency number in Office Profile.
6. **Unstaged edit in `PROMPT.md`:** `PROMPT.md` currently has an accidental cut/paste splice on lines 46–52 (unstaged). Keep it out of the `IMPLEMENTATION_PLAN.md` commit unless you want it fixed/reverted separately.
7. **Keylogger & Python helper:** `setup/keylogger/Windows/logs/` has only `.gitkeep` (no active `.log`), and `python` is unavailable so changelog entries are currently prepended directly following `SKILL.md` format.

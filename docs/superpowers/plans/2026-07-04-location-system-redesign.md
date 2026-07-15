# Location System Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the location interaction layer with info bars, card-based entrances, office mode, stay state, palace, and village outskirts.

**Architecture:** Location services own query/state logic, Foundation owns routes, UiPage scenes render screens, and Feature Metadata documents each new entry. Existing tax, warehouse, garrison, and village panels stay reused through `location_service_page.gd`.

**Tech Stack:** Godot 4 GDScript, UiPage/UiRouter, Foundation routes, JSON feature metadata.

---

### Task 1: Current-State Audit

**Files:**
- Read: `scripts/location/*.gd`
- Read: `scripts/ui/pages/location_service_page.gd`
- Read: `scenes/location/location_scene.tscn`
- Read: `scripts/foundation/routes/location_routes.gd`
- Read: `scripts/ui/navigation/ui_page_registry.gd`

- [x] Confirm `location_scene.tscn` is an empty Control scene.
- [x] Confirm `location_service_page.gd` supports `sub_panel` and reuses existing controllers.
- [x] Confirm `game_shell.gd` has a default two-level action fallback.

### Task 2: Service Verification Scripts

**Files:**
- Create: `scripts/tests/location_redesign_verify.gd`

- [ ] Add checks for town/village card lists, info bar fallback fields, stay state helpers, and outskirts board events.
- [ ] Run the script before production services exist and confirm it fails for missing services.

### Task 3: Location Service Layer

**Files:**
- Create: `scripts/location/location_scene_card_service.gd`
- Create: `scripts/location/location_info_bar_service.gd`
- Create: `scripts/location/location_market_summary_service.gd`
- Create: `scripts/location/location_stay_service.gd`
- Create: `scripts/location/palace_scene_service.gd`
- Create: `scripts/location/outskirts_board_service.gd`

- [ ] Implement service APIs with null-safe `World.state` checks.
- [ ] Keep UI rendering out of these services.
- [ ] Run `location_redesign_verify.gd` and confirm service checks pass.

### Task 4: Location Scene Page

**Files:**
- Create: `scripts/ui/pages/location_scene_page.gd`
- Modify: `scenes/location/location_scene.tscn`
- Modify: `scripts/ui/navigation/ui_page_registry.gd`

- [ ] Bind the page script to `location_scene.tscn`.
- [ ] Render top info bar via `LocationInfoBarService`.
- [ ] Render card buttons via `LocationSceneCardService`.
- [ ] Emit `action_requested` for all cards.

### Task 5: Office Mode

**Files:**
- Modify: `scripts/ui/pages/location_service_page.gd`

- [ ] Add `mode == "office"` left/right layout.
- [ ] Add tabs: overview, market, household, warehouse, garrison, tax, caravan.
- [ ] Reuse existing warehouse/garrison/tax/info controllers.
- [ ] Show read-only notice when `LocationPermissionService.can_player_manage()` is false.

### Task 6: Palace and Outskirts Pages

**Files:**
- Create: `scripts/ui/pages/palace_scene_page.gd`
- Add: `scenes/location/palace_scene.tscn`
- Create: `scripts/ui/pages/village_outskirts_page.gd`
- Add: `scenes/location/village_outskirts_page.tscn`
- Modify: `scripts/ui/navigation/ui_page_registry.gd`

- [ ] Palace renders civil/military areas, corridor, dialogue, and minimum feedback buttons.
- [ ] Outskirts renders 16 grid cells, dice roll, player marker, event log, and return button.

### Task 7: Routes, Actions, Metadata

**Files:**
- Modify: `scripts/foundation/routes/location_routes.gd`
- Modify: `scripts/ui/shell/game_shell.gd`
- Add: `data/foundation/features/location/{scene,palace,office,outskirts,stay}/feature.json`
- Add: `data/foundation/features/location/{scene,palace,office,outskirts,stay}/DESIGN.md`
- Modify: `data/foundation/features/location/service/feature.json`
- Modify: `data/foundation/features/location/service/DESIGN.md`
- Modify: `data/foundation/features/location/info/feature.json`
- Modify: `data/foundation/features/location/info/DESIGN.md`

- [ ] Add new `location.*` route entries.
- [ ] Add shell handling only for `location.stay`, `location.stop_stay`, and thin legacy compatibility if required.
- [ ] Ensure every new route has metadata and a page or FeatureStub fallback.

### Task 8: Verification

**Files:**
- Run: Godot parse check
- Run: FeatureAudit or architecture verification
- Run: `scripts/tests/location_redesign_verify.gd`

- [ ] No Parse Error.
- [ ] FeatureAudit does not report severe errors for new entries.
- [ ] Missing `location_id` goes to FeatureStub through Foundation required context.
- [ ] No new image assets generated.

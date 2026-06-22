# Romantic Flutter UI/UX Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the Romantic Flutter mobile UI from the 12 `design-previews` screens while preserving all existing providers, services, API calls, routes, and business behavior.

**Architecture:** Implement a presentation-only design system first, then migrate screens in five independently verifiable stages. Existing screen state classes retain data fetching and mutations; extracted widgets receive display values and callbacks only.

**Tech Stack:** Flutter, Dart, Material 3, Riverpod, go_router, flutter_test

---

## File Structure

### New Shared UI Files

- `romantic-flutter/lib/widgets/app_page.dart`: safe-area, background, scrolling, and shared mobile width behavior.
- `romantic-flutter/lib/widgets/page_header.dart`: eyebrow, title, subtitle, and trailing action.
- `romantic-flutter/lib/widgets/icon_well.dart`: semantic rounded icon block.
- `romantic-flutter/lib/widgets/romantic_button.dart`: primary, secondary, and danger buttons.
- `romantic-flutter/lib/widgets/content_state.dart`: loading, error, and retry presentation.
- `romantic-flutter/test/widgets/design_system_test.dart`: shared component widget tests.
- `romantic-flutter/test/router/shell_screen_test.dart`: floating navigation widget tests.

### Existing Shared UI Files To Modify

- `romantic-flutter/lib/theme/app_colors.dart`
- `romantic-flutter/lib/theme/app_theme.dart`
- `romantic-flutter/lib/widgets/page_background.dart`
- `romantic-flutter/lib/widgets/romantic_card.dart`
- `romantic-flutter/lib/widgets/gradient_card.dart`
- `romantic-flutter/lib/widgets/status_badge.dart`
- `romantic-flutter/lib/widgets/empty_state.dart`
- `romantic-flutter/lib/widgets/progress_stepper.dart`
- `romantic-flutter/lib/router/shell_screen.dart`

### Screens To Modify

- Stage 1: `login/login_screen.dart`, `couple/bind_screen.dart`
- Stage 2: `home/home_screen.dart`
- Stage 3: `task/task_screen.dart`, `task/task_create_screen.dart`, `task/task_detail_screen.dart`
- Stage 4: `gift/gift_screen.dart`, `gift/gift_create_screen.dart`, `gift/gift_detail_screen.dart`, `gift/exchanges_screen.dart`
- Stage 5: `me/me_screen.dart`, `about/about_screen.dart`

## Task 1: Establish The Design-System Contract

**Files:**
- Create: `romantic-flutter/test/widgets/design_system_test.dart`
- Modify: `romantic-flutter/lib/theme/app_colors.dart`
- Modify: `romantic-flutter/lib/theme/app_theme.dart`
- Modify: `romantic-flutter/lib/widgets/page_background.dart`
- Modify: `romantic-flutter/lib/widgets/romantic_card.dart`
- Modify: `romantic-flutter/lib/widgets/status_badge.dart`
- Modify: `romantic-flutter/lib/widgets/empty_state.dart`

- [ ] **Step 1: Write failing design-system widget tests**

Add tests that render `PageBackground`, `RomanticCard`, `StatusBadge`, and `EmptyState`; assert the shared semantic keys, visible labels, retry/action interaction, and no render exceptions at `390 × 844`.

- [ ] **Step 2: Verify the tests fail**

Run:

```bash
cd romantic-flutter
flutter test test/widgets/design_system_test.dart
```

Expected: failures because the new semantic keys and content-state behavior do not exist.

- [ ] **Step 3: Replace theme colors with preview tokens**

Update `AppColors` to expose cream, card, border, text, strawberry, peach, honey, mint, sky, lavender, and danger tokens from `design-previews/generate-page-previews.mjs`. Preserve existing public color names as aliases where screens still reference them.

- [ ] **Step 4: Normalize the Material theme**

Update `AppTheme.light` with the new color scheme, warm text hierarchy, 30px cards, 24px pill buttons, warm input borders, dialog styling, and consistent component themes.

- [ ] **Step 5: Implement shared background and state styling**

Make `PageBackground` render the cream gradient and non-interactive color blobs. Update cards, badges, and empty states to match the design previews and respect `MediaQuery.disableAnimations`.

- [ ] **Step 6: Verify the tests pass**

Run:

```bash
dart format lib/theme lib/widgets test/widgets
flutter analyze
flutter test test/widgets/design_system_test.dart
```

Expected: exit code 0 for all commands.

## Task 2: Add Shared Mobile Page Components

**Files:**
- Create: `romantic-flutter/lib/widgets/app_page.dart`
- Create: `romantic-flutter/lib/widgets/page_header.dart`
- Create: `romantic-flutter/lib/widgets/icon_well.dart`
- Create: `romantic-flutter/lib/widgets/romantic_button.dart`
- Create: `romantic-flutter/lib/widgets/content_state.dart`
- Modify: `romantic-flutter/test/widgets/design_system_test.dart`

- [ ] **Step 1: Write failing component tests**

Test that `AppPage` scrolls on a small phone, `PageHeader` renders optional actions, each `RomanticButton` variant invokes its callback, and `ContentState.error` invokes retry.

- [ ] **Step 2: Verify the tests fail**

Run:

```bash
flutter test test/widgets/design_system_test.dart
```

Expected: compilation failures because the new widgets do not exist.

- [ ] **Step 3: Implement the components**

Build presentation-only widgets with no Provider dependency. `AppPage` must support safe areas, configurable app bar, refresh behavior, bottom padding for shell pages, and a centered mobile content width.

- [ ] **Step 4: Verify the tests pass**

Run:

```bash
dart format lib/widgets test/widgets
flutter analyze
flutter test test/widgets/design_system_test.dart
```

Expected: exit code 0.

## Task 3: Rebuild Floating Bottom Navigation

**Files:**
- Create: `romantic-flutter/test/router/shell_screen_test.dart`
- Modify: `romantic-flutter/lib/router/shell_screen.dart`

- [ ] **Step 1: Write failing navigation tests**

Render the shell through a test `GoRouter`; assert four labels exist, the selected tab has the active semantic key, and tapping a tab changes the route.

- [ ] **Step 2: Verify the tests fail**

Run:

```bash
flutter test test/router/shell_screen_test.dart
```

Expected: failure because the new active-state key and preview-style tab structure do not exist.

- [ ] **Step 3: Implement the preview-style navigation**

Replace the glass expanding tab with the fixed floating cream capsule from the previews: four equal items, circular active gradient, always-visible labels, safe-area bottom padding, and unchanged route targets.

- [ ] **Step 4: Verify the tests pass**

Run:

```bash
dart format lib/router test/router
flutter analyze
flutter test test/router/shell_screen_test.dart
```

Expected: exit code 0.

## Task 4: Rebuild Login And Couple Binding

**Files:**
- Create: `romantic-flutter/test/screens/login_screen_test.dart`
- Create: `romantic-flutter/test/screens/bind_screen_test.dart`
- Modify: `romantic-flutter/lib/screens/login/login_screen.dart`
- Modify: `romantic-flutter/lib/screens/couple/bind_screen.dart`

- [ ] **Step 1: Write failing login and binding layout tests**

Test visible copy, phone/code field limits, validation messages, submitting disabled state, invite/accept mode switching, and six invite-code fields. Override providers only where required to avoid network calls.

- [ ] **Step 2: Verify the tests fail**

Run:

```bash
flutter test test/screens/login_screen_test.dart test/screens/bind_screen_test.dart
```

Expected: failures on the new layout keys and component structure.

- [ ] **Step 3: Rebuild login presentation**

Match `15-page-login.svg` using shared components while retaining `_handleLogin`, controllers, validators, Provider calls, and existing success/error messages.

- [ ] **Step 4: Rebuild binding presentation**

Match `05-page-couple-bind.svg` while retaining invite generation, copy, six-digit input, bind action, and navigation behavior.

- [ ] **Step 5: Verify stage 1**

Run:

```bash
dart format lib test
flutter analyze
flutter test
```

Expected: exit code 0.

## Task 5: Rebuild Home Screen

**Files:**
- Create: `romantic-flutter/test/screens/home_screen_test.dart`
- Modify: `romantic-flutter/lib/screens/home/home_screen.dart`

- [ ] **Step 1: Write failing home presentation tests**

Cover bound and unbound states, real couple and points values, empty task/gift sections, and navigation callbacks. Use Provider overrides and fixture model values.

- [ ] **Step 2: Verify the tests fail**

Run:

```bash
flutter test test/screens/home_screen_test.dart
```

Expected: failures on preview-specific section keys and hierarchy.

- [ ] **Step 3: Rebuild the home layout**

Match `04-page-home-refined.svg`: page header, couple summary, pending actions, today task, and gift wish sections. Keep `_fetchData`, task/gift fetching, refresh, and routes unchanged.

- [ ] **Step 4: Extract only pure presentation sections**

Move repeated home section layouts into private stateless widgets in the same file or focused files when they exceed a readable size. They must receive values and callbacks only.

- [ ] **Step 5: Verify stage 2**

Run:

```bash
dart format lib/screens/home test/screens/home_screen_test.dart
flutter analyze
flutter test
```

Expected: exit code 0.

## Task 6: Rebuild Task Flow

**Files:**
- Create: `romantic-flutter/test/screens/task_flow_test.dart`
- Modify: `romantic-flutter/lib/screens/task/task_screen.dart`
- Modify: `romantic-flutter/lib/screens/task/task_create_screen.dart`
- Modify: `romantic-flutter/lib/screens/task/task_detail_screen.dart`
- Modify: `romantic-flutter/lib/widgets/progress_stepper.dart`

- [ ] **Step 1: Write failing task-flow tests**

Cover task status tabs, task cards, create form fields, point/deadline controls, detail status, and action buttons. Verify empty/unbound and loading/error presentation.

- [ ] **Step 2: Verify the tests fail**

Run:

```bash
flutter test test/screens/task_flow_test.dart
```

Expected: failures on the new layout contract.

- [ ] **Step 3: Rebuild task list**

Match `06-page-task-list.svg`; preserve fetching, filtering, refresh, task actions, rejection dialog, creation route, and detail route.

- [ ] **Step 4: Rebuild task create**

Match `07-page-task-create.svg`; preserve controllers, category/assignee/points/deadline values, validation, submission, and pop behavior.

- [ ] **Step 5: Rebuild task detail**

Match `08-page-task-detail.svg`; preserve fetch, role-based actions, rejection flow, and status progression.

- [ ] **Step 6: Verify stage 3**

Run:

```bash
dart format lib/screens/task lib/widgets/progress_stepper.dart test/screens/task_flow_test.dart
flutter analyze
flutter test
```

Expected: exit code 0.

## Task 7: Rebuild Gift Flow

**Files:**
- Create: `romantic-flutter/test/screens/gift_flow_test.dart`
- Modify: `romantic-flutter/lib/screens/gift/gift_screen.dart`
- Modify: `romantic-flutter/lib/screens/gift/gift_create_screen.dart`
- Modify: `romantic-flutter/lib/screens/gift/gift_detail_screen.dart`
- Modify: `romantic-flutter/lib/screens/gift/exchanges_screen.dart`

- [ ] **Step 1: Write failing gift-flow tests**

Cover balance display, pending exchange actions, gift cards, create form, detail price/inventory state, exchange dialog entry, and exchange record status.

- [ ] **Step 2: Verify the tests fail**

Run:

```bash
flutter test test/screens/gift_flow_test.dart
```

Expected: failures on preview-specific layout keys and hierarchy.

- [ ] **Step 3: Rebuild gift list**

Match `09-page-gift-list.svg`; preserve fetching, pricing, exchange, confirmation/rejection, refresh, creation route, records route, and detail route.

- [ ] **Step 4: Rebuild gift create**

Match `10-page-gift-create.svg`; preserve image selection, controllers, quantity, validation, submission, and pop behavior.

- [ ] **Step 5: Rebuild gift detail**

Match `11-page-gift-detail.svg`; preserve role-specific price, inventory, exchange, confirmation, rejection, and refresh behavior.

- [ ] **Step 6: Rebuild exchange records**

Match `12-page-gift-exchanges.svg`; preserve fetching, refresh, status mapping, and records.

- [ ] **Step 7: Verify stage 4**

Run:

```bash
dart format lib/screens/gift test/screens/gift_flow_test.dart
flutter analyze
flutter test
```

Expected: exit code 0.

## Task 8: Rebuild Profile And About

**Files:**
- Create: `romantic-flutter/test/screens/profile_flow_test.dart`
- Modify: `romantic-flutter/lib/screens/me/me_screen.dart`
- Modify: `romantic-flutter/lib/screens/about/about_screen.dart`

- [ ] **Step 1: Write failing profile-flow tests**

Cover user/couple/points values, profile action entries, about navigation, logout entry, bound/unbound state, and about page content.

- [ ] **Step 2: Verify the tests fail**

Run:

```bash
flutter test test/screens/profile_flow_test.dart
```

Expected: failures on preview-specific section keys and hierarchy.

- [ ] **Step 3: Rebuild profile**

Match `13-page-me.svg`; preserve fetch, avatar upload, nickname editing, anniversary update, unbind, logout, and all routes.

- [ ] **Step 4: Rebuild about**

Match `14-page-about.svg`; preserve version and existing link behavior.

- [ ] **Step 5: Verify stage 5**

Run:

```bash
dart format lib/screens/me lib/screens/about test/screens/profile_flow_test.dart
flutter analyze
flutter test
```

Expected: exit code 0.

## Task 9: Final Mobile Visual And Regression Verification

**Files:**
- Modify only files required by discovered visual or regression issues.

- [ ] **Step 1: Run complete automated verification**

Run:

```bash
cd romantic-flutter
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Expected: exit code 0.

- [ ] **Step 2: Start the app on a phone simulator**

Run:

```bash
flutter devices
flutter run -d <phone-device-id> --dart-define=API_BASE_URL=http://localhost:3000
```

Expected: app starts without render exceptions.

- [ ] **Step 3: Inspect every route**

Compare each route with its matching `design-previews` SVG. Verify common phone sizes, safe areas, long values, empty/loading/error states, keyboard display, and no overflow warnings.

- [ ] **Step 4: Exercise original behavior**

Verify login, binding, refresh, task creation/action, gift creation/exchange/action, profile edit, unbind, logout, and all route transitions still call the original flows.

- [ ] **Step 5: Re-run complete verification after fixes**

Run:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Expected: exit code 0.

## Notes

- The workspace root and `romantic-flutter` directory are not Git repositories, so commit steps are intentionally omitted.
- Tests must be written and observed failing before production changes for each task.
- No Provider, Service, API, model, or route contract may be changed solely to simplify presentation work.

# Main Tabs Hybrid Refactor Design

## Context

LogixSSApp already has a Hybrid UI direction in progress. Shared pieces such as `LogixSurface`, `LogixMenuAndNotification`, and `CustomBottomNavBar` are available, while the main tabs still mix older horizontal rows, repeated card logic, and uneven spacing.

The refactor should cover the main employee tabs together:

- Home dashboard
- E-services and request entry
- Attendance
- Group Logix
- Profile

The goal is a cohesive app feel without disturbing controller behavior, permissions, routing, or API flows.

## Recommended Approach

Use shared chrome plus targeted polish on the main tabs.

This approach keeps the existing business logic stable while making the visible structure consistent. Shared widgets should carry the repeated visual language, and each main tab should use those widgets where the current layout is visibly old or duplicated.

## Visual Direction

The app should keep the approved Hybrid style:

- Branded gradient or deep-primary headers where the screen needs identity.
- Clean white surfaces for employee data, requests, cards, forms, and lists.
- Compact dashboard cards that scan quickly on mobile.
- Consistent bottom navigation and app-bar actions.
- Modern loading and empty states that match the same surface vocabulary.
- Horizontal content should feel intentional, with stable card sizes and clear section spacing.

## Component Boundaries

The shared layer should stay in `lib/widget/` and be expanded only when a pattern appears across more than one main tab.

Expected shared primitives:

- `LogixSurface` for white elevated content areas.
- Shared section heading or section band for tab content groups.
- Shared action/card container for dashboard and request shortcuts.
- App-bar action treatment through `LogixMenuAndNotification` and `LogixIconAction`.
- Bottom navigation through `CustomBottomNavBar`.

Avoid moving screen-specific controller code into the shared layer. Shared widgets should receive labels, icons, counts, loading states, and callbacks.

## Screen Plan

Home should become the reference screen for rhythm: banner, statistics, balances, payroll, requests, referrals, and other actions should use consistent sections and cards.

E-services should group request categories into modern sections and avoid raw nested rows where a shared section/list pattern can express the same content.

Attendance, Group Logix, and Profile should be checked against the same spacing, surface, app-bar, and navigation patterns so all main tabs feel related.

## Data Flow

Existing GetX controllers, route names, storage keys, permissions, and API calls remain in place. Refactoring should change presentation structure only unless a small extraction is needed to remove duplicated UI code.

Callbacks should continue to trigger the same navigation and controller calls currently used by the screens.

## Error, Loading, And Empty States

Existing status-code and controller state handling should remain intact. Where screens already show loading or no-data widgets, update the presentation to use the same visual language rather than changing the underlying logic.

## Verification

Primary verification should use the reliable existing build path:

```powershell
flutter build apk --flavor debugApp --debug --no-pub
```

If full build verification is blocked by the local environment, use the strongest available checks and report the exact blocker. Useful fallback checks include targeted Dart parsing, import checks, and focused static scans for renamed widgets or stale imports.

## Out Of Scope

- Rewriting controllers or API models.
- Changing authentication, notification, attendance, or request business rules.
- Replacing GetX navigation.
- Normalizing every secondary feature screen in this pass.

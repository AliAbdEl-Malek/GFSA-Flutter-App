# Main Tabs Hybrid Refactor Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the Home, E-services, Attendance, Group Logix, and Profile tabs feel like one coherent Hybrid app by tightening shared chrome, card, and section patterns without changing business logic.

**Architecture:** Keep GetX controllers, routes, and API calls untouched. Move repeated presentation into shared widgets under `lib/widget/` and then recompose the main tabs around those primitives so the app reads as one design system instead of five separate screens.

**Tech Stack:** Flutter, GetX, flutter_screenutil, existing asset icons, existing build pipeline.

---

### Task 1: Harden the shared chrome and section primitives

**Files:**
- Modify: `lib/widget/logix_chrome.dart`
- Modify: `lib/screen/homescreen/widget/home_page_card.dart`
- Create: `lib/widget/logix_section.dart`

- [ ] **Step 1: Add the shared section widget API**

```dart
class LogixSectionHeader extends StatelessWidget {
  const LogixSectionHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    color: kColorsDeepPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Make `LogixSurface` and `HomePageCard` more stable on small screens**

```dart
class HomePageCard extends StatelessWidget {
  const HomePageCard({
    super.key,
    required this.image,
    required this.name,
    this.onTap,
  });

  final String image;
  final String name;
  final VoidCallback? onTap;
}
```

Keep the card footprint fixed with `AspectRatio` or a bounded `SizedBox`, and make labels wrap safely instead of stretching the row.

- [ ] **Step 3: Run a quick widget-level sanity check**

Run:
```powershell
Get-Content lib\widget\logix_chrome.dart
Get-Content lib\screen\homescreen\widget\home_page_card.dart
```
Expected: the shared primitives compile cleanly in place with no duplicate imports or stale naming.

- [ ] **Step 4: Commit the shared primitive pass**

```powershell
git add lib/widget/logix_chrome.dart lib/widget/logix_section.dart lib/screen/homescreen/widget/home_page_card.dart
git commit -m "refactor: strengthen shared logix chrome"
```

### Task 2: Recompose the Home dashboard around shared sections

**Files:**
- Modify: `lib/screen/homescreen/home_screen.dart`
- Modify: `lib/screen/homescreen/banners_view.dart`
- Modify: `lib/screen/homescreen/widget/custom_card_balance.dart`
- Modify: `lib/screen/homescreen/widget/custom_card_request.dart`
- Modify: `lib/screen/homescreen/widget/custom_title.dart`

- [ ] **Step 1: Replace repeated section labels with `LogixSectionHeader`**

Use the same section treatment for:

```dart
LogixSectionHeader(title: 'Statistics of requests'.tr)
LogixSectionHeader(title: 'Balances'.tr)
LogixSectionHeader(title: 'payroll'.tr)
LogixSectionHeader(title: 'Requests'.tr)
LogixSectionHeader(title: 'All referrals'.tr)
LogixSectionHeader(title: 'Other'.tr)
```

- [ ] **Step 2: Keep the existing controller logic but tighten the layout**

Restructure the body into a single `SingleChildScrollView` with stable section spacing and horizontal lists built from the shared card sizes instead of ad hoc `Row` width behavior.

- [ ] **Step 3: Update the dashboard cards to share the same visual rhythm**

Use one card size for request, balance, and shortcut rows so the Home screen stops feeling like several unrelated bands.

- [ ] **Step 4: Run the screen in the existing build path**

Run:
```powershell
flutter build apk --flavor debugApp --debug --no-pub
```
Expected: build completes to `build\app\outputs\flutter-apk\app-debugapp-debug.apk`.

- [ ] **Step 5: Commit the Home pass**

```powershell
git add lib/screen/homescreen/home_screen.dart lib/screen/homescreen/banners_view.dart lib/screen/homescreen/widget/custom_card_balance.dart lib/screen/homescreen/widget/custom_card_request.dart lib/screen/homescreen/widget/custom_title.dart
git commit -m "refactor: unify home dashboard sections"
```

### Task 3: Normalize the E-services, Attendance, Group Logix, and Profile tabs

**Files:**
- Modify: `lib/screen/request/e_service_screen.dart`
- Modify: `lib/screen/attendance/attendance_preson.dart`
- Modify: `lib/screen/group_logix/group_logix_screen.dart`
- Modify: `lib/screen/profile/profile_Screen.dart`
- Modify: `lib/widget/button_navigator_bar.dart`

- [ ] **Step 1: Rework E-services into sectioned content blocks**

Keep the request routing logic intact, but present each request category with consistent section headers and fixed-width cards rather than raw nested horizontal rows.

- [ ] **Step 2: Rework Group Logix into a cleaner 2-row section layout**

Preserve the existing `apiGetGroupLogixSubject(...)` calls and counters, but move the content into two visually consistent rows with equal card sizing and a shared badge treatment.

- [ ] **Step 3: Tighten Attendance and Profile around the shared surface language**

Keep the existing profile data, attendance map, and no-internet/loading behavior, but wrap the main content in `LogixSurface` and align paddings, titles, and empties with the rest of the app.

- [ ] **Step 4: Verify navigation still lands on the same screens**

Manually confirm these route-entry points still behave the same:

```dart
Get.toNamed(NewRequestRoute);
Get.toNamed(attendanceRoute);
Get.to(CustomViewLogixScreen(...));
Get.offAll(const HomeScreen(), transition: Transition.noTransition);
```

- [ ] **Step 5: Commit the main tab normalization pass**

```powershell
git add lib/screen/request/e_service_screen.dart lib/screen/attendance/attendance_preson.dart lib/screen/group_logix/group_logix_screen.dart lib/screen/profile/profile_Screen.dart lib/widget/button_navigator_bar.dart
git commit -m "refactor: normalize main logix tabs"
```

### Task 4: Run verification and clean up stale imports

**Files:**
- Modify: any Dart files flagged by the build or import scan

- [ ] **Step 1: Run the full debug APK build**

Run:
```powershell
flutter build apk --flavor debugApp --debug --no-pub
```
Expected: a successful build, or a concrete Flutter/Dart error that points at a specific file or import.

- [ ] **Step 2: Fix any stale imports or renamed widget references**

If the build reports a broken import or symbol, update the exact file the compiler names and rerun the same build command immediately.

- [ ] **Step 3: Do one final static pass on the touched files**

Run:
```powershell
git diff --name-only
```
Expected: only the intended shared UI and tab files are still changing.

- [ ] **Step 4: Commit the verified refactor**

```powershell
git add -A
git commit -m "refactor: finish hybrid main tabs pass"
```

# AI Usage Log

Prompts I used while building **Notice 101** step by step, plus what I checked and fixed myself after each step.

---

## Prompt 1 — Project setup & theme
> setup flutter project with riverpod codegen, go_router, easy_localization en and bn and light n dark theme using #0891B2 #E6F6FA #0F2530 #E5484D

**What I checked / fixed:**
- `pubspec.yaml` had version conflict between `riverpod_generator` and `json_annotation` on Dart 3.11, so I pinned compatible versions and re-ran `flutter pub get`.
- Added `ThemeExtension` (`AppColors` & `AppSpacing`) so screens don't hardcode color hex or padding values.

## Prompt 2 — Domain models & mock data
> make freezed Notice model, NoticeCategory, NoticeFilter and 12 mock notices json in bangla and english from the pdf data

**What I checked / fixed:**
- Kept `n_001` to `n_005` exact from the PDF and added 7 more realistic student notices (`n_006`–`n_012`) with 3 optional `attachment_url` links.
- Added `NoticesDebugControls` interface in `domain/` so the UI debug sheet never imports anything from `data/`.

## Prompt 3 — Mock Dio API & local save
> create dio custom adapter with 5 sec delay for /notices, /notices?filter=unread, /read, /read-all and save read status in shared_preferences. also add debug bool for fail once and offline check

**What I checked / fixed:**
- Changed local storage from saving only read IDs to saving `{id: bool}` map, otherwise swipe-to-unread wouldn't stay unread after app restart.
- Added `isOfflineCheck` and `assetBundle` params in `MockNoticesAdapter` constructor so tests don't depend on device connectivity plugins.

## Prompt 4 — Riverpod controller & rollback
> write riverpod async notifier for notices: expand in place mark read, mark all read, double tap block, and rollback if api fail

**What I checked / fixed:**
- Fixed small UX issue: when user is on **Unread** tab and taps a notice, it shouldn't disappear right away. Kept the expanded card visible until collapsed or filter changed.
- Checked `pendingIds` and `isMarkingAllRead` so fast double-taps don't fire duplicate API calls.

## Prompt 5 — UI screens, filters & states
> build notice screen, filter chips with unread badge, notice card expand in place, swipe read/unread with undo, attachment chip, 5s skeleton, empty/error screen and debug bottom sheet

**What I checked / fixed:**
- Searched `presentation/` imports to make sure nothing imports from `data/`.
- Added `notice_time_formatter.dart` so `"09:45:00"` shows properly as `9:45 AM` in English and `সকাল ৯:৪৫` with Bangla digits in `bn`.

## Prompt 6 — Tests & docs
> write unit test for mock adapter and riverpod controller, and widget test for loading, expand, mark all read and rollback snackbar

**What I checked / fixed:**
- Fixed Riverpod 3 auto-dispose issue in controller error test by keeping a `container.listen` subscription, and used in-memory `AssetLoader` in widget tests so `easy_localization` loads consistently.
- Ran `dart format .`, `flutter analyze`, and `flutter test` after all edits — 0 lint issues and all 13 tests passing.

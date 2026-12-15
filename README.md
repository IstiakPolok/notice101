# Notice 101

A single-screen student notice board built with Flutter, Riverpod (`riverpod_annotation` codegen), `go_router`, `dio`, `freezed`, and `easy_localization` (English & বাংলা).

---

## How to Run

1. **Prerequisites:** Flutter `3.41.x` (Dart `3.11+`), Android/iOS emulator or device.
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run code generation (if you modify `@freezed` / `@riverpod` files):**
   ```bash
   dart run build_runner build
   ```
4. **Launch the app:**
   ```bash
   flutter run
   ```
5. **Verify quality & tests:**
   ```bash
   dart format .
   flutter analyze
   flutter test
   ```

### Testing All States in the App
- **Loading state:** Shows pulsing skeleton cards for 5 seconds on launch and on pull-to-refresh / Retry.
- **Error state:** Turn off internet/Wi-Fi on the device (checked via `connectivity_plus`), or tap the **tune icon** (top right) → enable **Fail next load once** and pull to refresh. Tap **Retry** after reconnecting.
- **Save failed (rollback):** Tap the **tune icon** → enable **Fail next save once**, then tap an unread notice or **Mark all read**. The item rolls back to unread and shows a floating snackbar with **RETRY**.
- **Empty state:** Tap the **tune icon** → enable **Return empty list once** and pull to refresh (or comment out the JSON load in `MockNoticesAdapter._ensureLoaded`). Switch to the **Unread** filter after reading all notices to see *"You're all caught up"*.
- **Bangla & Dark mode:** Available in the **tune icon** bottom sheet.

---

## Architecture & Key Decisions

- **Feature-first layering (`features/notices/{data,domain,presentation}`):**
  - `domain/` holds immutable `freezed` entities (`Notice`), filter/category enums, and abstract contracts (`NoticesRepository`, `NoticesDebugControls`).
  - `data/` implements `MockNoticesAdapter` (a custom Dio `HttpClientAdapter`), `NoticeDto`, `NoticesLocalStorage` (`SharedPreferences`), and `NoticesRepositoryImpl`. Concrete instances are bound in `main.dart` via `ProviderScope.overrides`, so **`presentation/` never imports `data/`**.
- **Dio `HttpClientAdapter` instead of a plain fake:** Repository code executes real `Dio` `GET`/`POST` calls (`/notices`, `/notices?filter=unread`, `/notices/{id}/read`, `/notices/{id}/unread`, `/notices/read-all`), making it trivial to swap in a real backend URL later.
- **Optimistic updates & safe rollback:** `NoticesController` updates the UI immediately on tap/swipe/`Mark all read`, guards against rapid double-taps via `pendingIds` / `isMarkingAllRead`, and rolls back only affected notices if the mock save fails.
- **Persistence of read state:** `NoticesLocalStorage` stores per-notice overrides (`Map<String, bool>`) in `SharedPreferences`, so both mark-read and swipe-to-unread changes survive app restarts.
- **Unread clarity without color alone:** Unread notices combine bold typography, a `"New"`/`"নতুন"` pill, a category dot, and a left accent bar; read notices step back visually.
- **Theme tokens via `ThemeExtension`:** All colors (`#0891B2`, `#E6F6FA`, `#0F2530`, `#E5484D`) and spacing constants live in `AppColors` and `AppSpacing` for consistent light and dark themes.

---

## What Was Cut (Scope Discipline)

- **No separate notice detail route:** Kept `go_router` minimal at `/` because the brief explicitly specifies expanding notices in place on a single screen.
- **No relative date grouping ("2 h ago", "Yesterday"):** The mock JSON only provides `"HH:mm:ss"` timestamps without calendar dates, so the formatter renders localized clock times (`9:45 AM` / `সকাল ৯:৪৫`) instead of inventing fake dates.
- **No search bar or push notifications:** Excluded to keep the main screen focused, calm, and scannable.

---

## What I Would Do With More Time

- Add golden tests across light/dark themes and `en`/`bn` locales to catch text-wrapping regressions (especially longer Bangla strings).
- Add a clean search bar and date-header grouping once backend timestamps include ISO-8601 dates.
- Cache the last successful notice payload locally so the board opens instantaneously with stale-while-revalidate refresh when offline.
- Integrate `talker` or structured logging + error reporting hooks around repository failures.

---

## AI Usage Log

All prompts, manual adjustments, and verification steps are documented sequentially in [`AI_USAGE_LOG.md`](AI_USAGE_LOG.md).

---

## Screenshots & Demo Recording

- **30-second screen recording:** [demo_30s.mp4](docs/media/demo_30s.mp4)

| | | |
| --- | --- | --- |
| ![Screen 1](docs/media/screen%20(1).jpeg) | ![Screen 2](docs/media/screen%20(2).jpeg) | ![Screen 3](docs/media/screen%20(3).jpeg) |
| ![Screen 4](docs/media/screen%20(4).jpeg) | ![Screen 5](docs/media/screen%20(5).jpeg) | ![Screen 6](docs/media/screen%20(6).jpeg) |
| ![Screen 7](docs/media/screen%20(7).jpeg) | ![Screen 8](docs/media/screen%20(8).jpeg) | ![Screen 9](docs/media/screen%20(9).jpeg) |
| ![Screen 10](docs/media/screen%20(10).jpeg) | | |

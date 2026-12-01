# Peers Global Leadership App (`leaderapp`) — Project Context

## 1. Repositories & Stack
- **Flutter Leadership App**: `d:\office project\LeaderApp-Fornt-end-`
  - Package: `leaderapp` | App ID: `com.unity.leadersapp` | Version: `1.0.0+4`
- **Laravel Backend (reference only unless explicitly asked)**: `C:\Users\malic\OneDrive\Documents\GitHub\unity-app-new`
- **SDK & Key Dependencies**:
  - Dart `^3.12.0` (Flutter `3.50.0` / Dart `3.14.0`)
  - State & DI: `flutter_bloc: ^8.1.6`, `equatable: ^2.1.0`
  - Network & Storage: `dio: ^5.8.0+1`, `flutter_secure_storage: ^9.2.4`, `hive_flutter: ^1.1.0`
  - Formatting & Locale: `intl: ^0.20.3`, `timezone: 0.11.2`, `phone_numbers_parser: 9.0.29`, `country_picker: ^2.0.28`
  - Firebase & Notifications: `firebase_core: ^5.1.0`, `firebase_messaging: ^17.0.1`, `flutter_local_notifications: ^22.3.3`, `permission_handler: 11.3.1`
  - Media & Platform: `video_player: ^2.14.0`, `url_launcher: ^6.3.2`, `lottie: 3.5.1`, `in_app_update: ^5.0.0`, Shorebird OTA (`shorebird.yaml`)
- **Strict Scope**: Leadership App ONLY. Never modify Member App social engagement or notification behavior.

## 2. Non-Negotiable Architecture & Governance Rules
- **Authoritative Rulebook**: `.agents/AGENTS.md` + `.rules/RULEBOOK.md` (**MVP + BLoC**).
  - **IGNORE** `.rules/flutter_project_rulebook.md` (truncated Clean Architecture template) and `.claude/skills/flutter-apply-architecture-best-practices/SKILL.md` (MVVM / `Provider` / `get_it` — explicitly banned by `.rules/RULEBOOK.md`).
- **Required Feature Directory Structure**: `lib/features/<feature_name>/` with `model/`, `view/` (+ `view/widgets/`), `presenter/`, `bloc/`.
  - Never put feature-specific widgets/models in `lib/core/`.
  - Never call `ApiClient`, `*RemoteDataSource`, or `*RepositoryImpl` directly from Views/Widgets (16 legacy views still do this — refactor rather than copy that pattern).
  - Always dispose `TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`, `Timer`, and `TextPainter`.
- **Dependencies**: Do NOT add new packages or modify `pubspec.yaml` / `pubspec.lock` unless explicitly requested. Only `flutter_bloc` is approved for state management.
- **Brand Vocabulary Rule (enforced by `test/content/brand_vocabulary_test.dart`)**:
  - **NEVER** use `"member"`, `"members"`, `"network"`, `"networking"`, or `"chapter"` in user-facing UI strings, comments/docs, or logs. Use **"Peer" / "Peers"**, **"Circle" / "Circles"**, **"Leadership" / "Community"**.
- **Zero Data Fabrication**: Never invent fallback KPIs, percentages (`90%`, `95%`), cities (`Ahmedabad`), counts, or status labels when API fields are missing. Show `'Unavailable'` or empty states.

## 3. Environments & API Contract (`lib/core/constants/api_endpoints.dart`)
- **Environments**:
  - `dev` (**CURRENT DEFAULT** when `--dart-define=ENV` is omitted): `https://dev.peersunity.com/api/v1`
  - `staging`: `https://staging-api.peersunity.com/api/v1`
  - `prod`: `https://peersunity.com/api/v1` (MUST pass `--dart-define=ENV=prod` for prod/release)
  - `local`: `http://localhost:8000/api/v1`
- **Endpoint Prefixing**:
  - Core endpoints use `/leader/*`: `/leader/auth/*`, `/leader/profile`, `/leader/dashboard/*`, `/leader/peers/*`, `/leader/teams/*`, `/leader/finance/*`, `/leader/reports/*`, `/leader/roles/*`, `/leader/notifications/*`, `/leader/system/app-config`, `/leader/asks/*`, `/leader/impacts*`, `/leader/p2p-meetings`, `/leader/business-deals`, `/leader/referrals`, `/leader/testimonials`, `/leader/peers-by-coins`, `/leader/requirements`, `/leader/activities/$type`, `/leader/members/$id/*`, `/leader/pending-requests*`, `/leader/leads/*`, `/leader/push-token`.
  - Unprefixed exceptions: `/circulars*`, `/members/limited`, `/contact-posts`, `/forms/recommend-peer`, `/user/push-token`, `/push-tokens`.
- **Caching**: `HiveCacheService.isCacheEnabled` is `false` globally (live-API mode).

## 4. Role-Based Access Control (RBAC)
- **14 `UserRole` enum values (`lib/core/enums/user_role.dart`)**:
  - Global: `superAdmin`, `globalFounder` (`SessionManager().isSuperAdmin` = `superAdmin || globalFounder`)
  - Regional / Vertical: `countryDirector`, `districtExecDirector` (DED), `industryDirector`
  - Circle Leadership: `circleDirector`, `circleFounder`, `circleChair`, `viceChair`, `secretary`, `committeeLeader`, `chairBusinessGrowth`, `chairMembership`, `chairEvents`
- **22 Permission Flags (`lib/core/models/leader_permissions.dart` & `lib/core/helpers/session_manager.dart`)**:
  - Driven dynamically from backend role matrix + `SessionManager().permissions`.
  - **Life Impact Approval Rule**: ONLY `superAdmin` (global) and `districtExecDirector` (district-scoped) may review/approve/reject pending Life Impacts (`canReviewLifeImpacts`). Prevent self-review and require >=3-char reason for rejections.

## 5. Complete Codebase Map (422 Dart files in `lib/`, 33 in `test/`)
- **Entry & Root (`lib/`)**: `main.dart`, `app.dart` (`themeMode: ThemeMode.light` currently), `firebase_options.dart`
- **Core (`lib/core/`, 56 files)**:
  - `constants/` (`api_endpoints.dart`), `enums/` (`user_role.dart`), `helpers/` (`session_manager.dart`), `models/` (`app_config_model.dart`, `leader_permissions.dart`)
  - `network/` (`api_client.dart` Dio + Bearer, `api_exception.dart`, `api_response.dart`)
  - `formatting/` (`app_formatters.dart`, `event_time_display.dart`, `event_time_zones.dart`, `money.dart`, `phone_number_helper.dart`)
  - `notifications/` (`app_notification_navigator.dart`, `notification_destination.dart`, `notification_highlight_wrapper.dart`, `notification_list_focus.dart`, `notification_navigator.dart`)
  - `routes/` (`app_routes.dart`, `app_page_route.dart`)
  - `services/` (`app_config_service.dart`, `local_notification_service.dart`, `notification_count_service.dart`, `push_notification_service.dart`, `top_banner_notification_service.dart`)
  - `storage/` (`hive_cache_service.dart`, `secure_storage_service.dart`)
  - `theme/` (`app_color.dart` modern tokens, `app_colors.dart` legacy light-only bridge, `app_motion.dart`, `app_spacing.dart`, `app_theme.dart`, `app_typography.dart` `LibreFranklin`)
  - `utils/` (`date_time_utils.dart`, `error_formatter.dart`, `monotone_spline.dart`)
  - `widgets/` (20 shared widgets: `enterprise_components.dart`, `custom_app_bar.dart`, `primary_button.dart`, `initials_avatar.dart`, `app_shimmer.dart`, `app_video_player.dart`, etc.)
- **Data (`lib/data/`, 20 files)**:
  - 10 Remote DataSources + 10 Repositories: `activities`, `auth`, `circulars`, `dashboard`, `finance`, `peers`, `referrals`, `reports`, `role_matrix`, `teams`.
- **24 Features (`lib/features/`, 343 Dart files)**:
  - Auth & Boot: `splash`, `login`, `otp`, `maintenance`
  - Main 5-Tab Shell: `dashboard` (tab 0 + bottom nav + circle switcher), `peers` (tab 1), `teams` (tab 2), `finance` (tab 3), `reports` (tab 4)
  - Drill-Downs & Operations: `leader_activities` (unified 32-stream activity & moderation drill-down), `impacts` (`ImpactsView` delegates to `LeaderActivitiesView`, plus `LifeImpactDetailView` & `ImpactModerationDialogs`), `circle_details` (30 files), `peer_profile` (45 files: full peer 360 + events/attendance + membership + 6 cloned ask/response screens), `role_management`, `circulars`, `notifications`, `profile`, `business_deals`, `p2p_meetings`, `requirements`, `member_activities`, `peers_by_coins`, `referrals`, `testimonials`.

## 6. Design System & Theme Caveat
- Font: Bundled `LibreFranklin` (`AppTypography`). Use `FontFeature.tabularFigures()` for metrics.
- Theme: Use `AppColor` (dark-mode aware via `Theme.of(context).brightness == Brightness.dark`) and `EnterpriseSurfaceCard` / `EnterpriseStatusBadge` / `EnterpriseMetricTile`.
- Avoid `AppColors.*` or hardcoded `Colors.white` (~130 legacy files still use them and break dark mode; migrate touched screens to `AppColor`).

## 7. Known High-Risk Gotchas & P0/P1 Debt (Do Not Re-Introduce)
- **Auth & RBAC**: `user_role.dart:68` maps `'admin'` -> `superAdmin`; `session_manager.dart` defaults unknown roles to `circleChair` & `clearSession()` skips `_roleCapabilitiesMatrix`/`_dynamicRoleLabels`; `leader_permissions.dart` has fail-open `true` defaults; `RoleManagement`, `RecordOfflinePayment`, `PublishCircular`, `PeerPostCard.onDelete`, `ReportExport` lack full RBAC guards.
- **Release & Network**: `ApiEndpoints` defaults to `dev` in release; `android/app/build.gradle.kts` falls back to debug keystore in release; `ApiClient` lacks host check on Bearer injection & 401 refresh; `auth_repository.dart` `updateProfile`/`uploadAvatar` drop 12 `UserSession` fields.
- **Life Impacts**: `LeaderActivitiesBloc` loads pending impacts via `getExtendedActivitiesFallback`, which blocks `districtExecDirector` in `activities_remote_datasource.dart:601`; `isLifeImpact` & `LifeImpactDetailModel.isPending` miss status/type aliases; `LifeImpactDetailBloc` lacks nested `try/catch` around post-mutation `getImpactDetail`.
- **Reports & Exports**: `report_export_service.dart` & `reports_export_section.dart` have HTML/XSS injection & CSV formula injection; `ReportsState.copyWith` cannot clear `attendancePercentage` to `null`; `ReportModel.isDummyPeer` hardcodes real Indian names (`"pooja sharma"`, `"siddharth verma"`).
- **iOS Build Blockers**: `project.pbxproj` targets iOS `13.0` (Firebase needs `15.0`), missing `Podfile`, `Runner.entitlements` (`aps-environment`), `UIBackgroundModes: remote-notification`, `ITSAppUsesNonExemptEncryption`, `PrivacyInfo.xcprivacy`, `peers_woodblock.wav` Xcode resource entry, UIScene notification delegate in `AppDelegate.swift`, `file_export` MethodChannel parity, and `AppIcon` PNGs have alpha channels (`ITMS-90717`).
- **Dead Code**: 44 unused `.dart` files exist (including 21 unused `*_presenter.dart` files and legacy `impacts_bloc/presenter/impact_card/create_impact_bottom_sheet`). Check callers before editing legacy files.

## 8. Commands
- Analyze: `flutter analyze`
- Tests: `flutter test`
- Brand vocabulary check: `flutter test test/content/brand_vocabulary_test.dart`
- Prod build: `flutter build apk --release --dart-define=ENV=prod` (always pass `--dart-define=ENV=prod`!)

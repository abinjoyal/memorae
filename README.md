# MEMORAE

**Your Life, Organized.**  
A personal document organizer and expiry reminder mobile application built with Flutter for Android.

---

## App Overview

MEMORAE helps users organize important personal documents using custom folders, store PDF and image files securely in app-private local storage, and manage document expiry reminders in one offline-first application.

### Latest Application Design

- **Single Main Screen:** **My Folders** is the only main application screen. MEMORAE does **not** use a separate Home Dashboard or Bottom Navigation.
- **Main Navigation Flow:**
  ```text
  Splash Screen → Onboarding Screen → My Folders Screen
  ```
- **Returning Users:** Users who have already completed onboarding skip directly from the Splash Screen to **My Folders**.

---

## Features

### Implemented
- **Splash & Onboarding Flow:**
  - Branded Splash Screen with startup routing based on onboarding completion (`SharedPreferences`).
  - Three-slide Onboarding Screen (*All Documents in One Place*, *Organize Your Documents*, *Never Miss an Expiry Date*) with `Skip`, `Back`, `Next`, and `Get Started` controls.
- **My Folders Screen (Empty State & Header):**
  - Header with **My Folders** title on the left and **Add Folder (`+`)**, **Notification (bell)**, and **Settings (gear)** actions on the right.
  - Minimal empty state displaying the folder icon, `"No folders yet"`, and `"Create your first folder to organize your important documents."` (folder creation is triggered exclusively from the top-right `+` icon).
- **Core Infrastructure:**
  - Material 3 light theme (Deep Emerald Green `#356B4A`, Dark Green `#203D2B`, Sage Green `#E4EFE5`, Warm Ivory `#F8F8F2`, Muted Gold `#C5A46D`, Charcoal `#26332C`).
  - `GoRouter` navigation for `/splash`, `/onboarding`, `/folders`, `/create-folder`, `/folder-details/:folderId`, `/reminders`, and `/settings`.
  - Drift SQLite database configuration (`PRAGMA foreign_keys = ON` and migration hooks), UUID-based app-private `LocalFileManager`, and service wrappers for local notifications, permissions, and biometric authentication.

### Planned
- **Folder Management:** Create custom folders, persist folders in Drift/SQLite, display populated user-created folders in a clean grid layout, and open Folder Details.
- **Document Organization:** Import PDF and image files, view document details, edit document metadata, and organize documents inside folders.
- **Expiry Reminders:** Track issue and expiry dates (`valid`, `expiringSoon`, `expired`, `noExpiry`), view upcoming/expired reminders, and schedule local notifications.
- **Security & Backup:** Optional PIN protection, biometric lock integration, and local backup/export.

---

## My Folders Screen UI

- **Header:**
  - Left: `My Folders` title (`#203D2B`, bold).
  - Right: Three horizontally aligned action icons:
    1. Add Folder (`+`) → `/create-folder`
    2. Notification (bell) → `/reminders`
    3. Settings (gear) → `/settings`
- **Empty State:** Shown when zero folders exist—displays only the Sage Green folder icon, `"No folders yet"`, and `"Create your first folder to organize your important documents."` with no center button or link.
- **Populated State (Planned):** Displays user-created folders in a clean grid without sample data; tapping a folder opens `/folder-details/:folderId`.

---

## Application Screens

| # | Screen | Route | Status | Purpose |
| --- | --- | --- | --- | --- |
| 1 | Splash Screen | `/splash` | Implemented | Initial loading and route resolution |
| 2 | Onboarding Screen | `/onboarding` | Implemented | Introduces MEMORAE to first-time users |
| 3 | My Folders Screen | `/folders` | Implemented (Empty State) | The only main application screen |
| 4 | Create Folder Screen | `/create-folder` | Route Placeholder | Creates custom folders |
| 5 | Folder Details Screen | `/folder-details/:folderId` | Route Placeholder | Displays documents inside a selected folder |
| 6 | Add Document Screen | — | Planned | Imports PDF or image files |
| 7 | Document Details Screen | — | Planned | Displays document information |
| 8 | Edit Document Screen | — | Planned | Updates document information |
| 9 | Reminders Screen | `/reminders` | Route Placeholder | Displays upcoming and expired documents |
| 10 | Settings Screen | `/settings` | Route Placeholder | Manages application preferences and security |
| 11 | Storage & Backup Screen | — | Planned | Manages local storage and backup |
| 12 | About Screen | — | Planned | Displays application information |

---

## Screenshots

> Screenshots will be added once feature screens are finalized.

| Screen | Preview |
| --- | --- |
| Splash Screen | *Planned* |
| Onboarding Screen | *Planned* |
| My Folders (Empty & Populated) | *Planned* |
| Folder Details & Document Views | *Planned* |
| Reminders & Settings | *Planned* |

---

## Technology Stack

Verified against [pubspec.yaml](pubspec.yaml):

| Layer | Technology |
| --- | --- |
| Framework | Flutter |
| Language | Dart (`^3.12.2`, null-safe) |
| Architecture | Clean Architecture |
| State Management | Riverpod (`flutter_riverpod`) |
| Navigation | GoRouter (`go_router`) |
| Local Database | Drift + SQLite (`drift`, `sqlite3_flutter_libs`) |
| Local File Storage | App-private storage (`path_provider`, `path`, `uuid`, `file_picker`) |
| Preferences | `shared_preferences` |
| Local Notifications | `flutter_local_notifications` |
| Permissions | `permission_handler` |
| Local Authentication | `local_auth` |
| Formatting | `intl` |

---

## Project Architecture

MEMORAE follows **Clean Architecture** with clear layer boundaries:

- **`lib/app/`** — Application entry point, root `MemoraeApp` widget, centralized `GoRouter` routes (`RouteNames`, `createAppRouter`), and app-level Riverpod providers.
- **`lib/core/`** — Application-wide infrastructure: constants, Material 3 theme, Drift SQLite setup, `StorageService` / `LocalFileManager`, platform services (notifications, permissions, local auth), utilities, extensions, exceptions, and reusable core widgets.
- **`lib/shared/`** — Cross-feature models, enums, and widgets shared across multiple features.
- **`lib/features/`** — Feature modules organized by feature:
  - `lib/features/splash/` — Splash screen, logo widget, and startup routing provider.
  - `lib/features/onboarding/` — Onboarding slides, indicator, navigation controls, and completion persistence.
  - `lib/features/folders/` — My Folders main screen, Create Folder screen, and Folder Details screen.

---

## Project Structure

```text
memorae/
├── assets/
│   ├── animations/
│   ├── fonts/
│   ├── icons/
│   └── images/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── providers/
│   │   │   └── app_providers.dart
│   │   └── router/
│   │       ├── app_router.dart
│   │       └── route_names.dart
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart
│   │   │   ├── asset_constants.dart
│   │   │   └── storage_constants.dart
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── daos/
│   │   │   └── tables/
│   │   ├── errors/
│   │   │   └── app_exception.dart
│   │   ├── extensions/
│   │   │   └── context_extensions.dart
│   │   ├── services/
│   │   │   ├── local_auth_service.dart
│   │   │   ├── notification_service.dart
│   │   │   └── permission_service.dart
│   │   ├── storage/
│   │   │   ├── local_file_manager.dart
│   │   │   └── storage_service.dart
│   │   ├── theme/
│   │   │   ├── app_colors.dart
│   │   │   ├── app_dimensions.dart
│   │   │   ├── app_text_styles.dart
│   │   │   └── app_theme.dart
│   │   ├── utils/
│   │   │   ├── date_utils.dart
│   │   │   ├── file_utils.dart
│   │   │   └── validators.dart
│   │   └── widgets/
│   │       ├── app_button.dart
│   │       ├── app_text_field.dart
│   │       ├── empty_state_widget.dart
│   │       └── loading_widget.dart
│   ├── features/
│   │   ├── folders/
│   │   │   └── presentation/
│   │   │       ├── providers/
│   │   │       ├── screens/
│   │   │       │   ├── create_folder_screen.dart
│   │   │       │   ├── folder_details_screen.dart
│   │   │       │   └── folders_screen.dart
│   │   │       └── widgets/
│   │   ├── onboarding/
│   │   │   └── presentation/
│   │   │       ├── providers/
│   │   │       │   └── onboarding_provider.dart
│   │   │       ├── screens/
│   │   │       │   └── onboarding_screen.dart
│   │   │       └── widgets/
│   │   │           ├── onboarding_indicator.dart
│   │   │           ├── onboarding_navigation.dart
│   │   │           └── onboarding_page.dart
│   │   └── splash/
│   │       └── presentation/
│   │           ├── providers/
│   │           │   └── splash_provider.dart
│   │           ├── screens/
│   │           │   └── splash_screen.dart
│   │           └── widgets/
│   │               └── splash_logo.dart
│   └── shared/
│       ├── enums/
│       ├── models/
│       └── widgets/
├── pubspec.yaml
└── README.md
```

---

## Installation and Setup

### Prerequisites
- Flutter SDK (compatible with Dart `^3.12.2`)
- Android Studio / Android SDK (Android emulator or physical Android device)
- Git

### Setup Commands

```bash
git clone https://github.com/abinjoyal/memorae.git
cd memorae
flutter pub get
flutter run
```

To run static analysis:

```bash
flutter analyze
```

---

## Permissions

MEMORAE requests only the runtime permissions required for its features:

- **Notifications (`POST_NOTIFICATIONS` on Android 13+):** Used to deliver upcoming document expiry reminders.
- **Biometrics / Device Credentials (`USE_BIOMETRIC`):** Used only when optional biometric protection is enabled.
- **File Selection:** Handled via the system file picker (`file_picker`), avoiding broad external storage permissions.

---

## Local Storage

- **Metadata (Drift / SQLite):** Folder and document metadata are stored locally in `memorae.db` with foreign key constraints enabled (`PRAGMA foreign_keys = ON`).
- **Document Binaries (App-Private Storage):** PDF and image files are never stored as blobs in SQLite. Imported files are copied by `LocalFileManager` into the app-private `memorae_documents/` directory with UUID-generated filenames, keeping them isolated from public galleries.
- **Offline-First:** Phase 1 operates completely locally with no external servers.

---

## Backup and Recovery

- **Current Status:** Local backup and export are **planned** and will be managed via the upcoming Storage & Backup screen.
- **Design Goal:** Export and restore local database metadata alongside app-private document files without requiring cloud accounts.

---

## Future Improvements

- Optional Google Drive integration.
- Optional Supabase cloud backup.
- Additional security improvements (PIN lock screen, configurable auto-lock, encrypted local backup).
- Additional document management features (populated folder grid, document viewer, edit metadata, search/filtering, and scheduled expiry notifications).

---

## Contributing

Contributions are welcome as the feature modules are developed. When contributing:

1. Follow the existing Clean Architecture boundaries (`app/`, `core/`, `shared/`, `features/`).
2. Run `dart format .` and `flutter analyze` before submitting changes.
3. Keep pull requests focused and well-documented.

---

## License

This project is currently private (`publish_to: 'none'` in `pubspec.yaml`). Add a `LICENSE` file when a distribution license is chosen.

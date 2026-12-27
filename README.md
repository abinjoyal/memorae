# MEMORAE

**Your Life, Organized.**  
A personal document, photo, and note organizer built with Flutter for Android.

---

## App Overview

MEMORAE helps users organize important personal documents (PDF, Word, PowerPoint, Excel, Text, Images) and quick notes using custom folders, store files securely in app-private local storage, and protect access with optional biometric authentication—completely offline-first.

### Application Design

- **Single Main Screen:** **My Folders** (`/folders`) is the only main application screen. MEMORAE does **not** use a separate Home Dashboard or Bottom Navigation.
- **Main Navigation Flow:**
  ```text
  Splash Screen → Onboarding Screen (first launch) → My Folders Screen
  ```
- **Optional Biometric Gate:** When Biometric Lock is enabled in Settings, returning users pass through **App Lock** (`/lock`) before opening **My Folders**.

---

## Features

### Implemented
- **Splash, Onboarding & App Lock:**
  - Branded Splash Screen resolving onboarding completion and optional biometric lock via `SharedPreferences`.
  - Three-slide Onboarding Screen (*All Documents in One Place*, *Organize Your Documents*, *Never Miss an Expiry Date*) with `Skip`, `Back`, `Next`, and `Get Started`.
  - `AppLockScreen` using `local_auth` for fingerprint/device credential unlock when enabled.
- **My Folders (`/folders`):**
  - Mobile file-manager style **3-column yellow folder grid** and **List View** toggle.
  - **Global Search** across all folders, documents, and notes.
  - **Sort** by Recent or A–Z.
  - **Long-press** any folder to **Rename** or **Delete**.
  - Bottom-right **`+` FAB** opening a minimal `"New folder"` bottom sheet.
  - Empty state displaying `"No folders yet"` when zero folders exist.
- **Folder Details (`/folder-details/:folderId`):**
  - Header with folder title, `"N items in total"`, in-folder **Search**, and **3-dot menu** (`Grid view`, `List view`, multi-select `Edit` & `Delete`, `Sort` by Date modified / Size / Filename / Type in Ascending/Descending order, `Delete folder`).
  - Bottom-right expandable **Radial `+` Menu** (`C` Camera, `P` Photo, `D` Document, `N` Notes).
- **Documents & Notes:**
  - **Add Document / Photo / Camera** with smart file/image preview card, title, and optional notes.
  - **Minimal Notes Editor** (distraction-free writing canvas; title auto-derived from the first line).
  - **Document Details:** Pinch-to-zoom `ImageViewerScreen` for images, external app opener via `open_filex` for PDF/Office files, **Move to Folder**, **Edit**, and **Delete**.
- **Settings, Storage & Theme:**
  - **Light / Dark / System** theme support (`AppTheme.light` and Deep Forest `AppTheme.dark`) persisted locally.
  - **Biometric Lock** and **Notifications** toggles.
  - **Storage & Backup** showing live file count, documents space, database metadata size, and total space used.
  - **About MEMORAE** with version and offline-first privacy summary.

### Planned
- Local backup archive export & restore (`.zip`)
- Optional Google Drive integration
- Optional Supabase cloud backup

---

## Application Screens

| # | Screen | Route | Status | Purpose |
| --- | --- | --- | --- | --- |
| 1 | Splash Screen | `/splash` | Implemented | Initial loading and route resolution |
| 2 | Onboarding Screen | `/onboarding` | Implemented | Introduces MEMORAE to first-time users |
| 3 | App Lock Screen | `/lock` | Implemented | Optional biometric/device lock gate |
| 4 | My Folders Screen | `/folders` | Implemented | Main screen with folder grid/list, search, sort & create |
| 5 | Folder Details Screen | `/folder-details/:folderId` | Implemented | Folder contents, multi-select, sort & radial `+` menu |
| 6 | Add Document / Note | `/add-document/:folderId` | Implemented | Camera, Photo, File import & minimal Notes editor |
| 7 | Document Details | `/document/:documentId` | Implemented | Preview, external open, move folder, edit & delete |
| 8 | Image Viewer | *(modal route)* | Implemented | Full-screen pinch-to-zoom image viewer |
| 9 | Edit Document / Note | `/document/:documentId/edit` | Implemented | Update metadata, replace file, or edit note |
| 10 | Reminders Screen | `/reminders` | Implemented | Lists documents with expiry dates |
| 11 | Settings Screen | `/settings` | Implemented | Theme, Biometric Lock, Notifications & links |
| 12 | Storage & Backup | `/storage-backup` | Implemented | Live local storage breakdown |
| 13 | About Screen | `/about` | Implemented | App version and privacy summary |

---

## Screenshots

> Screenshots will be added in a future documentation pass.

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
| Local Database | Drift + SQLite (`drift`, `sqlite3_flutter_libs`, `drift_dev`, `build_runner`) |
| Local File Storage | App-private storage (`path_provider`, `path`, `uuid`) |
| File & Media Picking | `file_picker`, `image_picker`, `open_filex` |
| Preferences | `shared_preferences` |
| Local Notifications | `flutter_local_notifications`, `timezone` |
| Permissions | `permission_handler` |
| Local Authentication | `local_auth` |
| Formatting | `intl` |

---

## Project Architecture

- **`lib/app/`** — App entry point (`main.dart`), `MemoraeApp` (`app.dart`), `GoRouter` routes (`app_router.dart`, `route_names.dart`), and app-level providers (`app_providers.dart`).
- **`lib/core/`** — Constants, Light & Dark Material 3 themes, Drift SQLite database (`app_database.dart`, `tables/`, `daos/`), `LocalFileManager` / `StorageService`, platform services (`notification_service.dart`, `permission_service.dart`, `local_auth_service.dart`), utilities, extensions, exceptions, and shared core widgets.
- **`lib/features/`** — Feature modules:
  - `splash/` — Startup splash and route resolution
  - `onboarding/` — 3-slide onboarding flow
  - `folders/` — My Folders grid/list, search, sort, rename/delete, Folder Details, and Radial `+` Menu
  - `documents/` — Add/Edit/Details/Image Viewer, repository, and providers
  - `reminders/` — Reminders list screen
  - `settings/` — Settings, App Lock, Storage & Backup, and About screens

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
│   │   ├── database/
│   │   │   ├── app_database.dart
│   │   │   ├── daos/
│   │   │   └── tables/
│   │   ├── errors/
│   │   ├── extensions/
│   │   ├── services/
│   │   ├── storage/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   └── features/
│       ├── documents/
│       ├── folders/
│       ├── onboarding/
│       ├── reminders/
│       ├── settings/
│       └── splash/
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
dart run build_runner build --delete-conflicting-outputs
flutter run
```

To run static analysis:

```bash
flutter analyze
```

---

## Permissions

- **Notifications (`POST_NOTIFICATIONS` on Android 13+):** Used when reminders/notifications are enabled in Settings.
- **Biometrics / Device Credentials (`USE_BIOMETRIC`):** Used when optional Biometric Lock is enabled.
- **Camera & Media:** Used by `image_picker` when capturing photos or selecting images.
- **File Selection:** Handled via the system file picker (`file_picker`).

---

## Local Storage & Privacy

- **Metadata (Drift / SQLite):** Folder, document, and reminder metadata are stored locally in `memorae.db` with `PRAGMA foreign_keys = ON`.
- **Document Binaries (App-Private Storage):** Imported files are copied by `LocalFileManager` into the app-private `memorae_documents/` directory with UUID-generated filenames, isolated from public media galleries.
- **100% Offline-First:** Data stays private on the user's device with no external servers.

---

## Future Improvements

- Local backup archive export & restore (`.zip`)
- Optional Google Drive integration
- Optional Supabase cloud backup
- In-app PDF viewer

---

## Contributing

1. Follow the existing Clean Architecture boundaries (`app/`, `core/`, `features/`).
2. Run `dart format .` and `flutter analyze` before submitting changes.
3. Keep pull requests focused and well-documented.

---

## License

This project is currently private (`publish_to: 'none'` in `pubspec.yaml`). Add a `LICENSE` file when a distribution license is chosen.

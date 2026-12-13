# Shared Enums

Centralized location for application-wide enums shared across multiple features.

Before adding an enum here, check `lib/core/utils/` to avoid duplicates:
- `ExpiryStatus` is defined in `lib/core/utils/date_utils.dart`.
- `DocumentFileType` is defined in `lib/core/utils/file_utils.dart`.

Candidate future shared enums (add when needed by features):
- `FolderViewType` (`grid`, `list`)
- `ReminderType` (`beforeExpiry`, `custom`)


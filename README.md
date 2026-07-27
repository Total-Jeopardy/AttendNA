# InvigilApp

Flutter mobile app for recording university exam invigilation attendance. The app is offline-first: every attendance write is committed to SQLite locally first, then synced to Supabase in the background.

## Architecture

| Layer | Technology | Purpose |
|---|---|---|
| Mobile | Flutter | Android and iOS app shell |
| State | Riverpod | Providers and screen state machines |
| Navigation | GoRouter | Declarative routes and bottom-nav shell |
| Local database | sqflite | Offline-first attendance data |
| Queue/settings | Hive | `settings`, `sync_queue`, `session_drafts` boxes |
| Backend | Supabase SDK | PostgreSQL, real-time sync, storage |
| Secure storage | flutter_secure_storage | Device identity and sensitive runtime values |
| Export | excel | Payment-ready `.xlsx` tally reports |
| Notifications | flutter_local_notifications | Daily attendance reminder |
| Audit images | image_picker | Screenshot proof capture |
| IDs | uuid | UUID v4 primary keys |

## V1 Boundaries

- No login or account management.
- No Dio network layer.
- No custom token refresh or token storage provider.
- Supabase SDK is used directly from repositories.
- Device identity is used for audit logging.
- Attendance records are never deleted; edits supersede records and create audit logs.

## Routes

Bottom-nav tabs:

- `/home` - Dashboard
- `/attendance` - Take Attendance
- `/sessions` - Sessions
- `/invigilators` - People
- `/settings` - Settings

Full-screen routes:

- `/periods` - Exam Periods
- `/venues` - Venues
- `/export` - Export
- `/audit` - Audit Log
- `/sessions/:sessionId` - Session Detail
- `/invigilators/:invigilatorId` - Invigilator Detail

## Feature Structure

Each feature owns its own data, domain, and presentation layers:

```text
lib/features/[feature_name]/
├── data/
│   ├── [feature]_model.dart
│   └── [feature]_repository.dart
├── domain/
│   └── [feature]_state.dart
└── presentation/
    ├── [feature]_providers.dart
    ├── [feature]_notifier.dart
    └── [feature]_screen.dart
```

Features do not import directly from other features. Shared widgets, storage, routing, design tokens, and utilities live in `lib/core/`.

## Design Tokens

Widgets must use the design system instead of hardcoded visual values:

- Colors: `Theme.of(context).extension<AppColorScheme>()!`
- Typography: `AppTypography`
- Spacing: `AppSpacing`
- Radii: `AppRadii`

Locked brand colors:

- Navy: `#0F2744`
- Teal: `#00BFA5`
- Slate: `#5B6B7C`

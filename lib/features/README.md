# Features

`features` contains the app's user-facing capabilities, grouped by feature. Put behavior and UI that belong to one capability here rather than in the shared `core` layer.

Feature folders include:

- `home/`: home screen.
- `hydration/`: water intake tracking, cups, and history.
- `migration/`: data migration.
- `notifications/`: notification-related behavior.
- `settings/`: app settings and personal goals.
- `setup/`: initial user setup.
- `summary/`: hydration summaries, charts, and statistics.

Where applicable, a feature is organized into `domain/` (business concepts and use cases), `data/` (persistence and mapping), and `ui/` (screens, state, and view models). Not every feature needs all three.

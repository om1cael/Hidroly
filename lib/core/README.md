# Core

`core` contains shared building blocks used across multiple features. Keep feature-specific behavior in `features` unless it is genuinely shared.

- `data/`: shared persistence code, including the Drift database, tables, mappers, and repository implementations.
- `domain/`: shared entities, value objects, enums, exceptions, and interfaces such as repositories and services.
- `providers/`: app-wide Riverpod providers.
- `ui/`: reusable UI components, state, view models, themes, and UI helpers.
- `logging/`: application logging.
- `navigation/`: app routes and navigation configuration.

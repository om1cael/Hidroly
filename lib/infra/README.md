# Infrastructure

`infra` contains implementations that interact with platform or external services. It keeps those integration details separate from feature behavior and shared domain interfaces.

- `backup/`: backup file handling.
- `battery/`: battery optimization integration.
- `health_connect/`: Health Connect access and synchronization.
- `notifications/`: local notification integration.

When adding an integration, keep platform-specific calls here and expose the behavior to the rest of the app through appropriate interfaces or providers.

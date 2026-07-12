# Architecture

```text
┌────────────────────────── UI (Widgets) ──────────────────────────┐
│  features/*/presentation  +  shared/widgets                      │
└──────────────────────────────┬───────────────────────────────────┘
                               │ watch / read
┌──────────────────────────────▼───────────────────────────────────┐
│  Controllers / Notifiers  (Riverpod)                             │
│  features/*/auth_controller, *_provider, *_controller            │
└──────────────────────────────┬───────────────────────────────────┘
                               │
┌──────────────────────────────▼───────────────────────────────────┐
│  Repositories   (lib/repositories/*)                             │
│  AuthRepository, UserRepository, InternshipRepository, ...       │
└──────────────────────────────┬───────────────────────────────────┘
                               │
┌──────────────────────────────▼───────────────────────────────────┐
│  Services / Firebase                                             │
│  FirebaseAuth, Firestore, Storage, Messaging, Analytics          │
└──────────────────────────────────────────────────────────────────┘
```

Principles:
- **Repository pattern** isolates Firebase from the rest of the app.
- **Riverpod providers** are the only DI surface.
- **Models** are immutable and hand-serialized (no codegen required for first run).
- **Errors** funnel through `ExceptionHandler` → typed `Failure` subclasses.
- **Routing** is centralized in `lib/routes/app_router.dart` with role-based redirects.

# smart_pos_app

## System Overview
smart_pos_app is a cross‑platform retail management solution built with Flutter.
It supports
- **Device types**: Android, iOS, Windows (desktop). 
- **Offline‑first** operation: all point‑of‑sale work is stored locally and encrypted on the device, then synced with **Supabase** when connectivity is available.
- **Admin portal**: a separate web app (Super‑Admin) for managing tenants, users, and audit data.

The core philosophy is **Separation of Concerns**: 
- **Presentation** – UI widgets, view‑models, navigation.
- **Domain** – entities, repositories, use‑cases, business policy.
- **Data** – data‑source adapters, persistence, DTOs.

### Key Security Principles
| Feature | Purpose | Implementation | Notes |
|---------|---------|----------------|-------|
| **Device Binding** | Prevent device impersonation | Store a hashed, randomly‑generated device token per registered device. Require the token in every authenticated request. | The token is rotated on each device reinstall and never stored in plain text on the device. |
| **RBAC (Role Based Access Control)** | Fine‑grained access to tenant resources | Supabase row‑level security (RLS) policies filter rows by `tenant_id` and `role`. | Policies enforce per‑tenant isolation; only `super_admin` bypasses via protected admin channels. |
| **Audit Log** | Immutable activity trail | **Primary reliance on PostgreSQL `SECURITY DEFINER` triggers** to record INSERT/UPDATE/DELETE on `products`, `invoices`, and `devices`. Updates and deletes are blocked via RLS (`USING (false)`), ensuring an immutable audit trail. Application code may supplement, but the database trigger is the source of truth.
| **TLS & Envelope Encryption** | Protect data in transit & at rest | Supabase uses TLS for client‑server traffic. **Local data encryption uses AES‑256‑GCM keys derived from a secure hardware-backed key store**: <br>• **Android**: keys generated in Android Keystore and wrapped with a user‑provided PIN/password. <br>• **Windows**: keys protected by DPAPI, unlocked with a password-derived encryption key. <br>• The master encryption key **must NOT** be derived solely from a weak passphrase; instead, use a KDF (e.g., Argon2id or PBKDF2) with a high‑entropy salt stored in the keystore. <br>• If no hardware keystore is available, fall back to a user‑provided passphrase protected by a memory‑hard KDF, and recommend enabling full‑device encryption.

### Clean‑Code Guidelines
- **SOLID** for domain services.
- No hard‑coded strings in UI files – use translation keys.
- Keep business logic out of widgets; expose via providers or BLoC.
- Use `sealed` classes for domain events.
- Private constructors for value objects.
- Unit tests for each use‑case, especially for RBAC‐related logic.
- 100% test‑coverage for security‑critical paths.
- Descriptive names: `Customer`, `Invoice`, `InventoryMovement`.
- Immutable data classes (`copyWith` pattern). 
- No global mutable state; everything passed via dependency injection.
- Use Dart `const` where possible to avoid runtime allocations.
- Avoid hard‑coded SQL; pass parameters to prepared statements.
- Apply the `await` keyword consistently; never swallow futures.

## Draft Folder Layout
```
smart_pos_app/
├── app/                # Flutter app (presentation layer)
│   ├── lib/
│   │   ├── core/     # app constants, utilities
│   │   ├── features/ # feature widgets & view‑models
│   │   └── generated/  # auto‑generated code
├── domain/             # business logic & entities
│   ├── entities/
│   ├── value_objects/
│   ├── repositories/
│   └── use_cases/
├── data/               # adapters, persistence, DTOs
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── supabase/
│   ├── migrations/
│   │   └── 001_init_security_schema.sql
│   └── functions/
├── tests/              # unit & integration tests
│   ├── domain/
│   ├── data/
│   └── integration/
├── docs/               # architecture, security design docs
│   └── architecture.md
├── .claude/
│   └── settings.json
└── README.md
```
**Build validity:** All three top‑level folders (`app/`, `domain/`, `data/`) contain a `pubspec.yaml` at the project root, making them valid Dart/Flutter packages. Running `flutter analyze` from the repo root checks all three packages; `dart test` discovers tests under `tests/` and any `test/` directories inside the packages. Ensure the root `pubspec.yaml` lists `app`, `domain`, and `data` as sub‑packages (or uses a Flutter workspace) so that `flutter analyze` and `dart test` work across the whole codebase.

## Next Steps
1. Add **Client‑side device token management** – generate/re‑rotate token on first launch, persist locally.
2. Implement a **Sync Service** that queues changes while offline and triggers nightly batched writes.
3. Create **Supabase functions** for high‑security operations (e.g., revoking device tokens). 
4. Add **unit tests** for authentication, RBAC, and audit logging. 
5. Integrate **Super‑Admin admin portal** with Supabase Auth.

---


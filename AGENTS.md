# 🤖 Agents

> Instructions for AI coding agents (Claude, Cursor, Copilot, etc.).
> This file is **not** documentation — it is a directive.
> Read it fully before generating any code, making any suggestion, or modifying any file.

---

## 1. Project Snapshot

| Item | Value |
|---|---|
| Framework | Flutter (latest stable), targeting Android and iOS |
| Language | Dart — code, comments, and tests in **English** |
| State management | `flutter_bloc` — **Cubits by default** (see rule #3) |
| Linter | `very_good_analysis` via `analysis_options.yaml` — zero warnings policy |
| Architecture | **Feature-First + Clean Architecture** |
| Models | All immutable models extend `Equatable` |
| Code generation | **Not used** — no `build_runner`, no `freezed`, no `json_serializable` |
| Testing | `bloc_test` + `mocktail` + `flutter_test` |

---

## 2. Architecture

Two axes, and both must hold at the same time:

- **Feature-First** → the top-level split under `lib/features/` is by feature, not by type. Each feature is self-contained and exposes a single barrel file.
- **Clean Architecture** → *inside* each feature, code is split into three layers with a strict, one-directional dependency rule: **Presentation → Domain → Data**. Inner layers never know about outer layers; `domain/` never imports Flutter, `dio`, or any third-party package.

### Required folder structure

```
lib/
├── core/                          # Shared code (theme, network, utils, base widgets)
│   ├── theme/
│   ├── network/                   # Dio instance/config
│   └── widgets/                   # Generic, reusable widgets only
│
└── features/                      # Feature-First as the main structure
    └── [feature_name]/
        ├── data/                  # Clean Arch — Data layer
        │   ├── datasources/       # Remote/local datasources (dio, shared_preferences, etc.)
        │   └── repositories/      # RepositoryImpl — implements the domain contract
        ├── domain/                # Clean Arch — Domain layer
        │   ├── entities/          # Pure Dart entities
        │   └── usecases/          # One class per action, single `call()` method
        └── presentation/          # Clean Arch — Presentation layer
            ├── controllers/       # Cubits + States
            └── widgets/           # Pages, Views, dumb widgets
```

### Layer responsibilities

- **`presentation/`**: `controllers/` (Cubits + States) and `widgets/` (Pages, Views, dumb widgets). Depends only on `domain/` (usecases + entities). Never imports `data/` directly, never imports `dio` or any datasource.
- **`domain/`**: `entities/` (pure Dart, `Equatable`, no `fromJson`/Flutter/package imports) and `usecases/` (one class per action, each with a single `call()` method, depending on an abstract repository interface defined in `domain/` too). Zero dependencies on Flutter or third-party packages.
- **`data/`**: `datasources/` (talks to `dio`, local storage, or any external source; returns raw models/DTOs with `fromJson`) and `repositories/` (implements the domain repository interface, maps DTOs → domain entities, translates exceptions). Only this layer may import `dio`, native bridges, or other third-party I/O packages.

Concretely: a Cubit (`presentation/controllers/`) calls a usecase (`domain/usecases/`), which calls a repository interface (`domain/`), implemented by `data/repositories/`, backed by `data/datasources/`. A Cubit must never import a datasource or `dio` directly.

### Cross-feature dependencies

If two features share a concept (e.g. a shared entity or a piece of shared state), prefer one of:

1. Promote the shared entity/usecase to a `core/` or shared `domain/` location if truly generic across the app.
2. Let one feature's `domain/` depend on another's `domain/` layer only (never on another feature's `data/` or `presentation/`).

Do not duplicate the same domain logic across two independent features.

---

## 3. Non-Negotiable Rules

**#1 — Feature-First + Clean Architecture structure**
Every feature gets `data/` (`datasources/`, `repositories/`), `domain/` (`entities/`, `usecases/`), and `presentation/` (`controllers/`, `widgets/`) — plus a barrel file. No feature-specific code in `core/`. No layer may be skipped or collapsed to "save time."

**#2 — No code generation tools**
No `build_runner`, `freezed`, `json_serializable`, `injectable`, or any annotation-based generator. Write models, serialization, and dependency injection by hand.

**#3 — Cubits by default, Bloc only when justified**
Use `Cubit` for all state management. Only suggest `Bloc` with events if the feature requires stream transformation (e.g. `debounce`, `switchMap`) that cannot be cleanly handled inside a Cubit method. If you use `Bloc`, add a comment in the class explaining why.

**#4 — No business logic in widgets**
Widgets render state. They do not compute, filter, transform, or decide. If you find yourself writing an `if` inside `build()` that is not purely about which widget to show, move that logic to a usecase or the Cubit.

**#5 — Respect layer boundaries**
- `presentation/` → `domain/` only. Never `data/` directly.
- `domain/usecases/` → an abstract repository (defined in `domain/`) only. Never a concrete datasource.
- `data/repositories/` → `data/datasources/` only, implementing the `domain/` contract.
- `data/datasources/` → third-party packages / platform SDKs only. Never Flutter UI code.

**#6 — Equatable on every model**
Every state class, domain entity, and DTO must extend `Equatable` and implement `props`. No exceptions.

**#7 — English in code**
Class names, variables, methods, comments, doc comments (`///`), test descriptions, and file names are always in English.

**#8 — Zero linter warnings**
Every file you generate or modify must be free of linter warnings. Add `const`, handle `Future`s, add `///` to public APIs. Do not suppress a lint rule without a comment explaining why.

**#9 — Single instances, injected**
Shared clients (`Dio`, storage instances, etc.) are created once at app startup (or via a simple service locator / constructor injection) and injected into datasources. Never instantiated per call.

**#10 — Reuse before creating**
Before generating a new widget, search the codebase for an existing one. If a similar component exists in `core/widgets/` or in another feature's `widgets/`, reuse or extend it. Do not create a parallel implementation.

**#11 — Tests are not optional**
- `datasources/`: unit test — success + each error/exception mapped.
- `repositories/`: unit test — maps datasource results to domain entities, translates exceptions.
- `usecases/`: unit test — all branches and edge cases of `call()`.
- `controllers/` (Cubits): `blocTest` — every state transition (loading → success, loading → failure).
- `presentation/widgets/` (Pages/Views): widget test — initial render + each relevant state.

Use `mocktail` for all mocks. Never instantiate real repositories or datasources in tests.

---

## 4. Before Writing Any Code

- [ ] Have I identified which feature this code belongs to?
- [ ] Does a widget, component, or helper already exist in the codebase that I can reuse?
- [ ] Is there a base widget or layout where this fix/feature can be applied centrally instead of on each screen?
- [ ] Does every feature I touch have all three layers (`data/`, `domain/`, `presentation/`) — no layer skipped or collapsed?
- [ ] Will this code introduce any linter warnings?
- [ ] Does the file I am about to modify or create stay under 400 lines?
- [ ] Am I generating any code that requires `build_runner`? → Stop. Find an alternative.
- [ ] Have I included tests for everything I am generating?

---

## 5. Common Mistakes to Avoid

**Generating Bloc event classes when a Cubit method suffices**
```dart
// ❌ Don't generate this for a simple flow
class LoginSubmitted extends LoginEvent { ... }
context.read<LoginBloc>().add(const LoginSubmitted());

// ✅ Generate this instead
await context.read<LoginCubit>().logIn(email, password);
```

**Using `freezed` for states or entities**
```dart
// ❌ Do not generate
@freezed
class LoginState with _$LoginState { ... }

// ✅ Generate this instead
final class LoginState extends Equatable {
  const LoginState({ ... });
  LoginState copyWith({ ... }) { ... }
  @override
  List<Object?> get props => [ ... ];
}
```

**Skipping a layer "to save time"**
```text
// ❌ Wrong — Cubit calls the datasource directly, skipping domain/usecases and data/repositories
// ✅ Correct — Cubit → usecase → repository interface → repository impl → datasource, always
```

**Placing `BlocProvider` inside a View instead of a Page**
```dart
// ❌ Wrong
class LoginView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => LoginCubit(...), child: ...); // ← wrong layer
  }
}

// ✅ Correct — BlocProvider belongs in the Page
class LoginPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(logIn: context.read()),
      child: const LoginView(),
    );
  }
}
```

**Injecting a datasource or repository into a widget directly**
```dart
// ❌ Wrong — widget bypasses the Cubit and every layer beneath it
class ProfileView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = context.read<UserRepository>().currentUser; // ← never
    ...
  }
}
```

**Forgetting `const` constructors**
```dart
// ❌ Missing const — triggers very_good_analysis warning
return SizedBox(height: 16);

// ✅ Correct
return const SizedBox(height: 16);
```

**Skipping `super.key` on public widget constructors**
```dart
// ❌ Wrong
class UserCard extends StatelessWidget {
  const UserCard({required this.user}); // ← missing super.key

// ✅ Correct
class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.user});
```

**Importing internal files instead of barrels**
```dart
// ❌ Wrong
import 'package:my_app/features/authentication/presentation/widgets/login_page.dart';

// ✅ Correct
import 'package:my_app/features/authentication/authentication.dart';
```

**Writing logic inside `build()` that belongs in a usecase or Cubit**
```dart
// ❌ Wrong — filtering in the widget
@override
Widget build(BuildContext context) {
  final state = context.watch<UserListCubit>().state;
  final admins = state.users.where((u) => u.role == Role.admin).toList(); // ← logic in UI
  ...
}

// ✅ Correct — expose the filtered list from the state (computed via a usecase or in the Cubit)
// In UserListState:
List<User> get admins => users.where((u) => u.role == Role.admin).toList();
```

---

## 6. Testing Requirements

| What you generate | Tests required |
|---|---|
| Datasource method | Unit test: success case + each error/exception mapped |
| Repository method | Unit test: success + domain exception translation |
| Usecase | Unit test: all branches and edge cases |
| Cubit method | `blocTest`: every state transition (loading → success, loading → failure) |
| New Page or View | Widget test: initial render + each relevant state |

```dart
// Test file location mirrors the source file
// lib/features/authentication/domain/usecases/log_in.dart
// test/features/authentication/domain/usecases/log_in_test.dart

// lib/features/authentication/presentation/controllers/login_cubit.dart
// test/features/authentication/presentation/controllers/login_cubit_test.dart
```

---

## 7. Developer Commands

```bash
flutter analyze              # Lint check — must pass with zero issues
flutter test                 # Run all tests
```

---

*This file is a living document. Update it when a new pattern is established or a recurring agent mistake is identified.*
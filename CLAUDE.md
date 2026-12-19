# CLAUDE.md

Guidance for AI coding agents working in this repo. Read it before making changes. Full architecture write-up: `docs/ARCHITECTURE.md`.

## Project

Flutter app that lists users from `GET https://jsonplaceholder.typicode.com/users`. It uses Cubit, Dio, dartz `Either`, freezed and Equatable, in a clean architecture layout (`core` / `domain` / `data` / `presentation`).

## Commands

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # after editing any @freezed file
flutter analyze                                            # must report "No issues found!"
flutter test                                               # must pass
dart format lib test
```

Before calling a task done, run `dart format`, `flutter analyze` and `flutter test`, and make sure all three are clean.

## Layout and the dependency rule

```
lib/core/           shared: Failure types, constants. Imports nothing from other layers.
lib/domain/         entities + abstract repositories. Pure Dart: NO flutter, dio or flutter_bloc imports.
lib/data/           repository implementations. May import domain and core. Never presentation.
lib/presentation/   bloc/ (cubits + states), ui/pages, ui/widgets. Imports domain and core. Never data.
lib/main.dart       composition root: the ONLY place concrete classes (Dio, *Impl) are built.
```

- Dependencies point inward. `presentation` → `domain` ← `data`.
- The UI and cubits depend on the **abstract** repository (`UserRepository`), never on `UserRepositoryImpl`.
- Use relative imports inside `lib/`, and `package:sandcup_project/...` imports in `test/`.

## Rules

### Domain
- Entities are immutable, extend `Equatable`, and list **every** field in `props`.
- Entities parse JSON with a `factory X.fromJson(Map<String, dynamic>)`, plus a `toJson`. Hard-cast required fields (`as int`) so bad data throws. Give optional fields defaults (`as String? ?? ''`). Parse nested objects only after an `is Map<String, dynamic>` check.
- New repository contracts go in `domain/repositories/` as `abstract interface class`, and their methods return `Future<Either<Failure, T>>`.

### Data
- Repository implementations **never throw**. Catch everything and return `Left(<Failure subtype>)`.
- Map `DioException` by `type` in a switch with no `default` (keep it exhaustive). Map `TypeError` / `FormatException` to `ParsingFailure`.
- Take `Dio` (and other dependencies) through the constructor. Never create them inside the class.
- Put new endpoints and timeouts in `core/constants/api_constants.dart`. No hard-coded URLs.
- **Keep the simulated failure.** `UserRepositoryImpl` must return `SimulatedFailure` on every 5th call (`failEvery`) and reset its counter. The assignment requires it, so don't remove it or "fix" it.

### Errors
- Add new error kinds as subclasses of `Failure` in `core/error/failure.dart`, each with a default user-facing message.
- Show the user `failure.message` only. Never raw exception text or stack traces.

### State management
- Use **Cubit**, not Bloc, unless a feature genuinely needs event streams or transformers.
- A state is a single `@freezed abstract class` with a `status` enum, data fields with `@Default`, and a nullable `String? errorMessage`. Don't switch to sealed unions without a reason; keeping data across states is deliberate.
- Cubits take their repositories as constructor parameters and fold `Either` results. No `try/catch` in cubits.
- Guard against duplicate requests: return early if `state.status == loading`.
- Check `isClosed` after every `await` before emitting.
- When an action fails, clear the stale data and set `errorMessage`. When it starts or succeeds, set `errorMessage: null`.
- After editing a `@freezed` file, re-run `build_runner` and commit the regenerated `*.freezed.dart`.

### UI
- Pages create their cubit in a `BlocProvider`, reading repositories with `context.read<...>()`. Widgets never build repositories or Dio.
- Map state to widgets with an **exhaustive `switch` on `status`**. Don't add a `default` branch.
- Keep long-lived wrappers such as `RefreshIndicator` or `Scaffold` **outside** `BlocBuilder`. Use `buildWhen` / `BlocSelector` when only part of the state matters.
- Use `const` constructors wherever possible. Give list items stable keys (`ValueKey(entity.id)`).
- Any full-screen message or error view must stay scrollable (`AlwaysScrollableScrollPhysics` / `SliverFillRemaining`) so pull-to-refresh keeps working.
- Split widgets into small `StatelessWidget`s in `ui/widgets/`, not private `_buildX()` methods.
- Import Material through `package:material_ui/material_ui.dart`; this Flutter version moves Material into that package.
- During a refresh with data already loaded, keep the list visible. Show the full-screen spinner only when there's no data.

### Testing
- Every cubit method gets `bloc_test` coverage for success, empty, failure and duplicate-call cases. Use `mocktail` mocks of the **abstract** repository.
- Repository tests mock `Dio` and cover parsing, each error mapping, and the simulated-failure counter.
- Tests mirror the `lib/` path: `lib/x/y.dart` → `test/x/y_test.dart`.
- Never weaken or delete a failing test to make a change pass. Fix the code, or explain why the test is wrong.

## Adding a new feature (checklist)

1. Entity in `domain/entities/` (Equatable + fromJson/toJson).
2. Abstract repository method in `domain/repositories/` returning `Either<Failure, T>`.
3. Implementation in `data/repositories/`, with every error mapped to a `Failure`.
4. Freezed state + cubit in `presentation/bloc/`, then run `build_runner`.
5. Page + widgets in `presentation/ui/`, with an exhaustive status switch.
6. Wire the concrete dependencies in `main.dart`.
7. Tests for the cubit (`bloc_test`) and the repository.
8. `dart format` → `flutter analyze` → `flutter test`, all clean.
9. Update `README.md` / `docs/ARCHITECTURE.md` if the structure or behaviour changed.

## Don'ts
- Don't add new state-management, DI or networking packages (Provider, Riverpod, GetX, get_it, http) without being asked.
- Don't put business logic or API calls in widgets.
- Don't use `print`. Surface errors through `Failure`.
- Don't edit `*.freezed.dart` by hand.

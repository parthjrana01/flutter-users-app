# Architecture

The app follows a lightweight **clean architecture** with three layers. Dependencies point inward: presentation → domain ← data. The domain layer depends on nothing else in the app.

```
┌──────────────────────────────────────────────────────────┐
│ presentation                                             │
│   UsersPage ──(BlocBuilder)──► UserCubit ──► UserState   │
└───────────────────────────────┬──────────────────────────┘
                                │ depends on the abstraction
┌───────────────────────────────▼──────────────────────────┐
│ domain                                                   │
│   UserRepository (abstract)      User / Address / ...    │
└───────────────────────────────▲──────────────────────────┘
                                │ implements
┌───────────────────────────────┴──────────────────────────┐
│ data                                                     │
│   UserRepositoryImpl ──► Dio ──► jsonplaceholder API     │
└──────────────────────────────────────────────────────────┘
```

## Layers

### `core/`
Code shared by every layer.
- `error/failure.dart` defines the `Failure` base class (`Equatable`, carries a user-facing `message`) and its subtypes: `ServerFailure`, `NetworkFailure`, `ParsingFailure`, `SimulatedFailure` and `UnexpectedFailure`.
- `constants/api_constants.dart` holds the base URL, endpoint paths and timeouts.

### `domain/`
The business core, written in plain Dart with no Flutter or Dio imports.
- **Entities** (`User`, `Address`, `Geo`, `Company`) are immutable and extend `Equatable` for value equality. Each has a `fromJson` factory and a `toJson`. The required fields (`id`, `name`) are hard-cast, so a malformed payload throws and becomes a `ParsingFailure`. Optional fields fall back to safe defaults.
- **`UserRepository`** is the contract the presentation layer depends on:
  ```dart
  Future<Either<Failure, List<User>>> fetchUsers();
  ```

### `data/`
Talks to the outside world.
- **`UserRepositoryImpl`** calls the API through an injected `Dio`, parses the response into entities and **never throws**. Every outcome comes back as `Right(users)` or `Left(failure)`:
  - `DioException` → `NetworkFailure` / `ServerFailure` / `ParsingFailure` / `UnexpectedFailure`, depending on the exception type
  - `TypeError` / `FormatException` from parsing → `ParsingFailure`
  - **Simulated failure:** an internal counter returns `Left(SimulatedFailure)` on every 5th call (`failEvery`), skips the network, and resets.

### `presentation/`
- **`UserState`** is one `freezed` class:
  ```dart
  UserState({UserStatus status, List<User> users, String? errorMessage})
  enum UserStatus { initial, loading, success, empty, failure }
  ```
  `freezed` provides value equality and `copyWith`, including setting `errorMessage` back to `null`. Keeping `users` beside `status` lets a refresh keep the current list on screen.
- **`UserCubit`** receives the repository through its constructor, so tests can pass a mock. `fetchUsers()`:
  1. returns immediately if a fetch is already running (no duplicate requests)
  2. emits `loading`, keeping the current users and clearing the error
  3. folds the `Either` into `failure` (clears users, sets the message), `empty` or `success`
  4. skips the emit if the cubit was closed in the meantime
- **UI**
  - `UsersPage` creates the cubit in a `BlocProvider` (reading the repository from `RepositoryProvider`) and starts the first fetch.
  - `_UsersView` puts a `RefreshIndicator` *outside* the `BlocBuilder`, so state changes don't rebuild it. The builder maps each `UserStatus` to a widget with an exhaustive `switch`.
  - `UserList` / `UserTile` / `MessageView` are small stateless widgets with `const` constructors. List items use `ValueKey(user.id)`.

## Data flow (one fetch)

```
User pulls to refresh
  → RefreshIndicator.onRefresh → cubit.fetchUsers()
  → emit(loading, users kept)              UI: list stays, refresh spinner shows
  → repository.fetchUsers()
      → Dio GET /users → List<User>        → Right(users)
      → or exception / 5th call            → Left(Failure)
  → emit(success | empty | failure)        UI: list | empty message | error + Retry
  → Future completes                       RefreshIndicator hides its spinner
```

## Dependency wiring

`main.dart` is the composition root. It builds one configured `Dio`, wraps it in `UserRepositoryImpl`, and provides it as `UserRepository` through `RepositoryProvider`. Nothing below `main.dart` creates its own dependencies. There's no service locator; constructor injection plus `RepositoryProvider` is enough at this size.

## Testing strategy

| Test file                                  | What it covers                                                                 |
| ------------------------------------------ | ------------------------------------------------------------------------------ |
| `test/presentation/bloc/user_cubit_test.dart` | `bloc_test` with a mocked repository: success, empty, failure, keeping the list during refresh, a failed refresh, the error clearing on retry, ignoring calls during a fetch |
| `test/data/repositories/user_repository_impl_test.dart` | Mocked `Dio`: full JSON parsing, the 5th-call failure and counter reset, error mapping |

## Design decisions

| Decision | Why |
| --- | --- |
| Cubit over Bloc | One action (fetch) and no complex event streams, so events would be ceremony. |
| Single state class + `UserStatus` enum (rather than a sealed union) | Keeps `users` across states, so a refresh doesn't blank the screen, and still makes all four states explicit. |
| `Either<Failure, T>` from the repository | Errors are part of the type. The cubit never needs `try/catch`, and every error path is handled where the `Either` is folded. |
| Abstract repository in `domain/` | Presentation depends on a contract, not on Dio, and it's easy to mock. |
| `fromJson` on the domain entities | The payload is small and maps 1:1 to the entity, so a separate data model/mapper would just duplicate it. If the API and the domain models diverge, add DTOs in `data/models/`. |
| Committed `*.freezed.dart` | Reviewers can `flutter run` without running `build_runner` first. |

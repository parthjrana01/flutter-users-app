# Users App

A Flutter app that fetches users from a REST API and shows them in a list, built with **Cubit (flutter_bloc)** and a clean architecture layout.

- **API:** `GET https://jsonplaceholder.typicode.com/users`
- **Each user shows:** name, email, phone and website
- **States:** Loading, Success, Empty and Error, each handled explicitly
- **Pull-to-refresh** calls the API again
- **Unit tests** cover the Cubit (with `bloc_test`) and the repository

> **Note:** every **5th** API call fails on purpose, so you can see the error state and Retry without turning off your network. See [Simulated failure](#simulated-failure).

---

## Screenshots

| Success | Error (5th call) | Loading |
| :---: | :---: | :---: |
| <img src="docs/screenshots/success.png" width="250" alt="List of users with name, email, phone and website"> | <img src="docs/screenshots/error.png" width="250" alt="Error message with a Retry button"> | <img src="docs/screenshots/loading.png" width="250" alt="Centred loading spinner"> |

---

## Tech stack

| Concern            | Package                              |
| ------------------ | ------------------------------------ |
| State management   | `flutter_bloc` (Cubit)               |
| Networking         | `dio`                                |
| Functional errors  | `dartz` (`Either<Failure, T>`)       |
| Value equality     | `equatable` (entities), `freezed` (state) |
| Testing            | `flutter_test`, `bloc_test`, `mocktail` |

---

## Download

Try it without building. Get an APK from the [latest release](https://github.com/parthjrana01/flutter-users-app/releases/latest):

| APK | Size | Use it for |
| --- | --- | --- |
| **[app-arm64-v8a-release.apk](https://github.com/parthjrana01/flutter-users-app/releases/latest/download/app-arm64-v8a-release.apk)** | ~15 MB | Almost any Android phone from the last ~8 years (64-bit ARM). **Recommended.** |
| [app-release.apk](https://github.com/parthjrana01/flutter-users-app/releases/latest/download/app-release.apk) | ~44 MB | Universal: also runs on old 32-bit phones and x86_64 emulators. |

To install it, open the file on an Android phone and allow "Install unknown apps" when asked. It's a release build signed with a debug key, which is fine for testing but isn't meant for the Play Store.

---

## Getting started

### Prerequisites

- Flutter **3.50+** (stable channel), Dart SDK **^3.14.0**
- An emulator, simulator or physical device (Android, iOS, web or desktop)

Check your setup:

```sh
flutter --version
flutter doctor
```

### 1. Clone and install dependencies

```sh
git clone https://github.com/parthjrana01/flutter-users-app.git
cd flutter-users-app
flutter pub get
```

### 2. (Optional) Regenerate code

The generated freezed file (`user_state.freezed.dart`) is committed, so the app runs straight after `pub get`. If you change `user_state.dart`, regenerate it:

```sh
dart run build_runner build --delete-conflicting-outputs
```

### 3. Run the app

```sh
flutter devices          # list available devices
flutter run              # run on the default device
flutter run -d chrome    # or pick a specific one
```

### 4. Run the tests

```sh
flutter test
```

### 5. Static analysis

```sh
flutter analyze
```

---

## Features in detail

| State       | What the user sees                                                    |
| ----------- | --------------------------------------------------------------------- |
| **Loading** | A centred `CircularProgressIndicator` (first load or Retry)           |
| **Success** | A `ListView.separated` of users, one `ListTile` each                  |
| **Empty**   | A "No users found" message (still pull-to-refreshable)                |
| **Error**   | The error message and a **Retry** button                              |

- **Pull-to-refresh:** the current list stays on screen while it refreshes; the `RefreshIndicator` shows progress. If the refresh fails, the error screen appears.
- **No duplicate requests:** a fetch started while another is running is ignored. This covers rapid Retry taps and repeated pulls.
- **Error handling:** timeouts, no connection, bad HTTP status and malformed JSON each map to their own `Failure` with a readable message.

### Simulated failure

`UserRepositoryImpl` keeps a request counter. On every **5th** call it returns `Left(SimulatedFailure)` without calling the API, then resets the counter. To see it: open the app (call 1), then pull to refresh four times. The 5th call shows the error screen, and Retry works again.

The rate is set by `UserRepositoryImpl.failEvery`.

---

## Project structure

```
lib/
├── main.dart                     # Composition root: builds Dio + repository, starts the app
├── core/
│   ├── constants/                # API base URL, endpoints, timeouts
│   └── error/                    # Failure hierarchy
├── domain/
│   ├── entities/                 # User, Address, Geo, Company (Equatable + fromJson)
│   └── repositories/             # Abstract UserRepository (the contract)
├── data/
│   └── repositories/             # UserRepositoryImpl (Dio, error mapping, failure counter)
└── presentation/
    ├── bloc/                     # UserCubit, UserState (freezed) + UserStatus enum
    └── ui/
        ├── pages/                # UsersPage (BlocProvider + state switch)
        └── widgets/              # UserList, UserTile, MessageView

test/
├── data/repositories/            # Repository tests (parsing, counter, error mapping)
└── presentation/bloc/            # Cubit tests (bloc_test)
```

For layer responsibilities, data flow and design decisions, see **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)**.

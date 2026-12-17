# GigTasks

A task manager for gig workers. Create, edit, delete and complete tasks, filter by priority and status, and see everything sorted by due date.

Built with **Flutter**, **Riverpod** for state management, **clean architecture**, **Firebase Authentication** and **Cloud Firestore**.

## Features

- Email/password registration and login with clear error messages (wrong password, email already in use, no network, etc.)
- Create, edit, delete and view tasks (title, description, due date, priority: low / medium / high)
- Mark tasks complete or incomplete with one tap
- Filter by status (All / To do / Done) and priority (Any / Low / Medium / High)
- List sorted by due date, earliest first, with overdue tasks highlighted
- Swipe a task left to delete it, with an Undo option
- Works offline: Firestore keeps a local cache and syncs when the connection returns
- Material 3 design, light and dark themes, responsive on phones and tablets

## Architecture

Each feature is split into three layers. Dependencies only point inward: presentation depends on domain, data depends on domain, and domain depends on nothing.

```
lib/
  core/                      shared theme, validators, errors, Firebase providers
  features/
    auth/
      domain/                AppUser, AuthRepository (interface), use cases
      data/                  Firebase data source, repository implementation
      presentation/          Riverpod providers, AuthGate, AuthPage
    tasks/
      domain/                Task, TaskFilter, TaskRepository (interface), use cases
      data/                  TaskModel (Firestore mapping), data source, repository implementation
      presentation/          Riverpod providers, list page, form page, widgets
```

State management (Riverpod):

| Provider | Purpose |
| --- | --- |
| `authStateProvider` | Stream of the signed-in user; `AuthGate` uses it to pick the screen |
| `authControllerProvider` | Sign in / register / sign out with loading and error state |
| `tasksProvider` | Live stream of the user's tasks from Firestore |
| `taskFilterProvider` | Current priority and status filter |
| `visibleTasksProvider` | Tasks after filtering, sorted by due date |
| `taskControllerProvider` | Create / update / delete / toggle with error reporting |

Data model: `users/{uid}/tasks/{taskId}` with `title`, `description`, `dueDate`, `priority`, `isCompleted`, `createdAt`. Security rules (`firestore.rules`) let a user read and write only their own tasks and validate the fields on write.

## Design decisions

- **Filtering is done on the device.** A task list for one person is small, and filtering locally avoids composite Firestore indexes and keeps the UI instant.
- **Writes don't block when offline.** Firestore saves locally first; the app stops waiting for server confirmation after a few seconds so the UI never hangs.
- **No code generation.** Plain Riverpod providers, so the project runs with `flutter pub get` and nothing else.

## Run it

1. Install Flutter and the Firebase CLI, then sign in: `firebase login`
2. Create a Firebase project. Enable **Authentication > Email/Password** and create a **Firestore** database.
3. In the project folder run `dart pub global activate flutterfire_cli`, then `flutterfire configure` and pick your project. This generates `lib/firebase_options.dart`.
4. Publish the security rules: `firebase deploy --only firestore:rules` (or paste `firestore.rules` into the Firebase console).
5. `flutter pub get`, then `flutter run`

Android note: set `minSdk` to 23 in `android/app/build.gradle(.kts)`.

## Tests

`flutter test` runs unit tests for the filter and sort logic and the due-date labels.

## Build

`flutter build apk --release` produces `build/app/outputs/flutter-apk/app-release.apk`.

# AI Usage Log

**Project:** Service Management App — TMA3084 Software Engineering Laboratory, Lab Exercise 7

This log records AI assistance used while building the App. Each entry states the prompt given, what the tool proposed, and which suggestions were accepted or rejected, with reasons.

## Firebase Authentication

- **AI Tool:** Claude
- **Prompt Used:**
  > "Guide me through Firebase Authentication"

- **Generated Suggestions:**
  - Implements `firebase_auth` and an `AuthService` class wrapping `createUserWithEmailAndPassword()`, `signInWithEmailAndPassword()` and `signOut()`.
  - Implements validators in `validators.dart`: email format, required fields, minimum password length and matching confirm password.
  - Mapped `FirebaseAuthException` codes to friendly messages (wrong credentials, email already used, no connection).
  - Implements success and error snackbars on `register_page.dart` and `login_page.dart`.
  - Implements `AuthGate` using `authStateChanges()`
  - Registration signs the new user out and opens Login.

- **Accepted Changes:**
  - Email/Password as the only sign-in method.
  - `AuthService` and `AuthGate`.
  - Logout from the Service Page, returning to Home through `AuthGate`.

- **Rejected Changes:**
  - Google sign-in, because the lab only requires Email/Password.
  - Email link (passwordless) sign-in.

- **Reasons for Decisions:**
  - Validation stops incomplete or mismatched details before calling Firebase.
  - `AuthGate` removes the need to navigate manually after login or logout.

## Cloud Firestore CRUD on the Service Page

- **AI Tool:** Claude
- **Prompt Used:**
  > "Implement Create, Read, Update and Delete for services using Cloud Firestore, with a confirmation dialog before delete and security rules."

- **Generated Suggestions:**
  - A `ServiceRepository` class using `cloud_firestore`, storing records at `users/{uid}/services/{serviceId}` with `title`, `description`, `icon` and timestamps.
  - Create: `add()` saves a new service with a server timestamp.
  - Read: `watchAll()` streams the list with `snapshots()`, newest first, shown in a `StreamBuilder`.
  - Update: `update()` saves the edited fields and an `updatedAt` time.
  - Delete: `delete()` runs only after the user confirms in an `AlertDialog`.
  - One bottom-sheet form (`ServiceForm`) for both adding and editing, with an icon picker.
  - `firestore.rules` allowing signed-in users to access only their own services, with checks on the fields and their lengths.

- **Accepted Changes:**
  - Cloud Firestore as the database, in production mode with the published rules.
  - Private per-user records, so each account sees only its own services.

- **Rejected Changes:**
  - none
  - 
- **Reasons for Decisions:**
  - Firestore's live streams update the list after every add, edit or delete.
  - Per-user paths and rules meet the task's requirement for appropriate security rules.
  - One form for add and edit keeps the code and design consistent.
  - A confirmation dialog prevents accidental deletion.
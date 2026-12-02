## Test Run — 2 December 2026
## Test Execution & Coverage: ServiceHive (Lab 7)

- **Test Files:** `test/validators_test.dart`, `test/auth_pages_test.dart`, `test/service_repository_test.dart`, `test/service_page_test.dart`
- **Targets:** `Validators`, `LoginPage`, `RegisterPage`, `ServiceRepository`, `ServicePage`
- **Command:** `flutter test --coverage`
- **Status:** Passed (8/8 tests passing, 0 failures)

### Test Results
- **Email validation:** passed — empty and invalid emails are rejected, a valid one is accepted.
- **Password match:** passed— mismatched passwords are rejected, matching ones accepted.
- **Login requires both fields:** passed — shows `'Email is required'` and `'Password is required'`.
- **Valid login:** passed — signs the user in using a mock Firebase Auth.
- **Failed login:** passed — shows `'Incorrect email or password.'`.
- **Register mismatch:** passed — shows `'Passwords do not match'`.
- **CRUD on the repository:** passed — create, read, update and delete using a fake Firestore.
- **Delete confirmation:** passed — Cancel keeps the service, Delete removes it.

### Line Coverage (`coverage/lcov.info`)
- `lib/utils/validators.dart`: 13/15 lines (86.7%)
- `lib/pages/login_page.dart`: 32/38 lines (84.2%)
- `lib/services/auth_service.dart`: 10/24 lines (41.7%)
- `lib/utils/messages.dart`: 7/7 lines (100.0%)
- `lib/widgets/auth_layout.dart`: 17/17 lines (100.0%)
- `lib/widgets/loading_button.dart`: 6/6 lines (100.0%)
- `lib/widgets/password_field.dart`: 13/14 lines (92.9%)
- `lib/pages/register_page.dart`: 28/42 lines (66.7%)
- `lib/theme/app_theme.dart`: 0/18 lines (0.0%)
- `lib/services/service_repository.dart`: 16/17 lines (94.1%)
- `lib/models/service_item.dart`: 8/8 lines (100.0%)
- `lib/pages/service_page.dart`: 85/100 lines (85.0%)
- `lib/widgets/service_card.dart`: 27/27 lines (100.0%)
- `lib/widgets/service_form.dart`: 0/64 lines (0.0%)
- `lib/utils/service_icons.dart`: 1/1 lines (100.0%)
- **Total:** 263/398 lines (66.1%)
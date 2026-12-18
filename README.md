# Instaclone: Sign Up UI with validation

A Flutter assignment replicating an Instagram-style sign-up screen, with form validation and simulated duplicate-user checking. It uses an original name and logo and is not affiliated with Instagram.

## Features
- Sign-up fields: email, full name, username, password, confirm password
- Inline error messages under invalid fields
- `isEmailAlreadyRegistered()` in `lib/services/auth_service.dart` shows **"User already exists"**
- Success `AlertDialog` with an **OK** button
- Login screen, loading state, and protection against double submits

## Validation rules
| Field | Rule |
|---|---|
| Email | Required, valid format (`user@example.com`) |
| Full name | Required, at least 3 characters, letters only |
| Username | Required, at least 3 characters; letters, numbers, `.` and `_` |
| Password | Required, at least 8 characters |
| Confirm password | Must match the password |

## Screenshots
| Sign up | Validation errors |
|---|---|
| <img src="screenshots/1_signup_screen.png" width="300"> | <img src="screenshots/2_validation_errors.png" width="300"> |

| User already exists | Success pop-up |
|---|---|
| <img src="screenshots/3_user_already_exists.png" width="300"> | <img src="screenshots/4_success_popup.png" width="300"> |

## Run
```
flutter pub get
flutter run
flutter test
```

## Test data
- Already registered: `test@gmail.com`, `msalman@gmail.com`
- Demo login: `msalman@gmail.com` / `Demo1234`

This is a demo: accounts are stored on the device only. Do not enter a real password.

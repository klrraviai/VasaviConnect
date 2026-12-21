# Vasavi Connect – Manikonda

Phase 1 Flutter prototype for Sri Vasavi Mata Organization, Manikonda.

## Included

- Responsive dashboard for web and mobile widths
- Demo events and member directory screens
- Notifications and profile screens
- Login and registration UI previews with client-side validation
- Admin dashboard and donation placeholders
- Clearly labelled synthetic demonstration data

## Not included

- Real authentication
- Supabase or other backend connection
- Real member records
- Payment processing
- Push, email, WhatsApp or SMS delivery
- Production authorization

These features must not be presented as active until securely implemented and reviewed.

## Requirements

- macOS on Apple Silicon
- Flutter stable 3.50 or later
- Google Chrome for web testing
- Xcode only for iOS builds
- Android Studio only for Android builds

## Run the web prototype

```bash
cd vasavi_connect
flutter pub get
flutter run -d chrome
```

## Validation

```bash
flutter analyze
flutter test
```

## Safety

Use only synthetic records while developing. Do not place real member information, passwords, payment details or provider secrets in source files or AI prompts.

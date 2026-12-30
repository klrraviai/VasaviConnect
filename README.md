# Vasavi Connect – Manikonda

Phase 2 Flutter prototype for Sri Vasavi Mata Organization, Manikonda.

## Included

- Responsive dashboard for web and mobile widths
- Demo events and member directory screens
- Notifications and profile screens
- Supabase-ready login and registration flows
- Membership registration application submission
- Admin and donation previews
- Synthetic demonstration data remains clearly labelled

## Not included

- Real organization-specific data
- Payment processing
- Push, email, WhatsApp or SMS delivery
- Production authorization review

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
./scripts/run_web.sh
```

The script loads Supabase values from `.env.local`. In VS Code, use **Run and Debug → Vasavi Connect (Chrome)**.

## Configure Supabase securely

Create a Supabase project, then start Flutter with public, non-secret configuration values:

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Do not put project keys or secrets in source files. Enable email confirmation and configure allowed redirect URLs in Supabase Auth before using real accounts.

Apply migrations in the Supabase SQL editor in filename order:

1. `supabase/migrations/202612210001_initial_schema.sql`
2. `supabase/migrations/202612220002_harden_phase2.sql`
3. `supabase/migrations/202612230003_fix_registration_and_family_rls.sql`
4. `supabase/migrations/202612240004_app_features_and_security.sql`
5. `supabase/migrations/202612260003_fix_profile_policy.sql`
6. `supabase/migrations/202612260005_member_self_service.sql`

The publishable key is intended for client applications. Never place a Supabase service-role/secret key in Flutter or source control.

For local development, copy `.env.local.example` to `.env.local`; never commit `.env.local`. Load values into Flutter with your local tooling or pass `--dart-define` values when launching.

## Validation

```bash
flutter analyze
flutter test
```

## Safety

Use only synthetic records while developing. Do not place real member information, passwords, payment details or provider secrets in source files or AI prompts.

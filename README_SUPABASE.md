# Supabase setup

1) Create a Supabase project, get the Project URL and anon key.
2) Put them into `lib/supabase_config.dart` or pass via --dart-define:
   - SUPABASE_URL
   - SUPABASE_ANON_KEY
3) Enable Email auth in Supabase Dashboard.
4) (Later) Create tables: contacts, lists, users_meta and wire the services.

Run with defines (optional):

- flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...

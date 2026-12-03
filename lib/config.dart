/// Supabase settings, passed at build time so they stay out of the repo:
///
///     flutter run --dart-define-from-file=config/supabase.json
///
/// See config/supabase.example.json. Without them the app runs on the
/// built-in sample routes.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
);

const supabaseConfigured =
    supabaseUrl != '' && supabasePublishableKey != '';

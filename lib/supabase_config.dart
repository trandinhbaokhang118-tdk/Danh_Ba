class SupabaseConfig {
  // TODO: Điền URL và anon key từ Supabase Project Settings
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ipktnongddytrcingrtq.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imlwa3Rub25nZGR5dHJjaW5ncnRxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAyMjg0MDIsImV4cCI6MjA3NTgwNDQwMn0.Qp83qy51FLg_7MWDMSTDa7NiDiZGPivLPzOrrfDWH-o',
  );
}

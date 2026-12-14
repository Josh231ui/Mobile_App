// Fill these two values with the ones from your Supabase project:
// Project Settings > API > Project URL and "anon public" key.
class SupabaseConfig {
  static const String url = 'https://ynkrihzbkgsipnyawgzp.supabase.co';
  static const String anonKey =
      'sb_publishable_B7piw7vA1uXgx0cLweuRCQ_1P5zWEwo';

  static bool get configured =>
      !url.contains('YOUR-PROJECT-REF') && !anonKey.contains('YOUR-ANON-KEY');
}

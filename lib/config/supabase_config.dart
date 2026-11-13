class SupabaseConfig {
  static const url = 'https://koxmieaighoncqbjlpqj.supabase.co';
  static const anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtveG1pZWFpZ2hvbmNxYmpscHFqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk4MDgzNTIsImV4cCI6MjEwNTM4NDM1Mn0.cdQpvT6Rk1VKJB2SsXM7WvRaJcHm2W4rTGATZ3RaKxg';

  static bool get isConfigured =>
      url.startsWith('https://') &&
      !url.contains('PASTE_') &&
      anonKey.isNotEmpty &&
      !anonKey.contains('PASTE_');
}
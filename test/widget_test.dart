import 'package:flutter_test/flutter_test.dart';

import 'package:studentrecord/config/supabase_config.dart';

void main() {
  test('uses the configured Supabase project', () {
    expect(SupabaseConfig.isConfigured, isTrue);
    expect(SupabaseConfig.url, 'https://koxmieaighoncqbjlpqj.supabase.co');
  });
}

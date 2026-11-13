import 'package:shared_preferences/shared_preferences.dart';

class AccountEmailService {
  static const _key = 'known_account_emails';

  Future<List<String>> loadEmails() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_key) ?? <String>[];
  }

  Future<void> rememberEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) return;

    final preferences = await SharedPreferences.getInstance();
    final emails = preferences.getStringList(_key) ?? <String>[];
    emails.removeWhere((item) => item.toLowerCase() == normalizedEmail);
    emails.insert(0, normalizedEmail);
    await preferences.setStringList(_key, emails.take(5).toList());
  }
}
import 'package:flutter/material.dart';

class ConfigurationScreen extends StatelessWidget {
  const ConfigurationScreen({super.key, this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_off, size: 52, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 20),
                Text('Connect your Supabase project', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                const Text('Paste the Project URL and anon key into lib/config/supabase_config.dart, then restart the app.'),
                if (error != null) ...[
                  const SizedBox(height: 16),
                  Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

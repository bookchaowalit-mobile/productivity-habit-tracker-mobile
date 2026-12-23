import 'package:flutter/material.dart';
import '../observability/sentry_setup.dart';

class AboutScreen extends StatelessWidget {
  final bool crashReporting;
  AboutScreen({super.key, bool? crashReporting})
      : crashReporting = crashReporting ?? sentryEnabled(sentryDsn);

  @override
  Widget build(BuildContext context) {
    final titles = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Privacy', style: titles),
          const SizedBox(height: 8),
          const Text(
            'Your habits are saved on this device. There is no account, '
            'advertising or analytics.',
          ),
          if (crashReporting) ...[
            const SizedBox(height: 8),
            const Text(
              'If the app crashes, it sends a crash report to Sentry with the '
              'error type and where in the code it happened.',
            ),
          ],
          const SizedBox(height: 8),
          const SelectableText(
            'Full policy: github.com/bookchaowalit-mobile/'
            'productivity-habit-tracker-mobile/blob/main/PRIVACY.md',
          ),
          const SizedBox(height: 24),
          Text('Contact', style: titles),
          const SizedBox(height: 8),
          const SelectableText('bookchaowalit@gmail.com'),
          const SizedBox(height: 24),
          const Text('Made by Chaowalit Greepoke · bookchaowalit.com'),
        ],
      ),
    );
  }
}

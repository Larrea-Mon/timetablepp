import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/widgets.dart';

/// The privacy policy, shown in full, plus a contact link.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static final Uri _contactUrl = Uri.parse('https://github.com/Larrea-Mon');

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Text('Privacy policy', style: text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Last updated: $_lastUpdated',
            style: text.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(_summary, style: text.titleMedium),
          for (final (heading, body) in _sections) ...[
            const SizedBox(height: 20),
            Text(heading, style: text.titleSmall),
            const SizedBox(height: 4),
            Text(body, style: text.bodyMedium),
          ],
          const SizedBox(height: 24),
          Card.outlined(
            child: ListTile(
              leading: const Icon(Icons.mail_outline),
              title: const Text('Contact me'),
              subtitle: const Text(
                'Questions or feedback? Message me on GitHub.',
              ),
              trailing: const Icon(Icons.open_in_new),
              onTap: () async {
                if (!await launchUrl(_contactUrl) && context.mounted) {
                  showMessage(context, 'Couldn\'t open the link.');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

// The same policy is published in PRIVACY.md at the repository root (the
// public link for the Play Store). Keep both in sync, and update the date
// whenever the text changes.
// The app name with word joiners (U+2060) between the plus signs, so a line
// is never broken inside it ("Timetable+" / "+").
const String _app = 'Timetable\u2060+\u2060+';

const String _lastUpdated = '10 December 2026';

const String _summary =
    '$_app does not collect, send or share any of your data. '
    'Everything you enter stays on your device.';

const List<(String, String)> _sections = [
  (
    'What the app stores',
    'The subjects, lessons, exams, homework, holidays and settings you enter '
        'are saved only on your device, in storage private to the app. '
        '$_app has no accounts, no analytics, no ads and no internet '
        'connection, so this information never leaves your phone through the '
        'app.',
  ),
  (
    'Permissions',
    'The app asks to send notifications, set exact alarms, vibrate and run '
        'after your phone restarts. These are used only to deliver reminders '
        'for your lessons, homework and exams on time. If you turn on '
        'auto-mute, the app also asks for Do Not Disturb access, which it uses '
        'only to silence your phone while a lesson is in progress. None of '
        'these permissions are used to collect information.',
  ),
  (
    'Device backups',
    'If Android\'s device backup is turned on, Android may include the app\'s '
        'data in your phone\'s backup, which Google stores in your account. '
        'This is handled by Android under your Google account settings; '
        '$_app never sees or sends that backup.',
  ),
  (
    'Deleting your data',
    'You can delete all of your data at any time by uninstalling the app, or '
        'from Android Settings › Apps › $_app › Storage › Clear storage.',
  ),
  (
    'Links to other sites',
    'The "Contact me" button opens GitHub in your browser. GitHub\'s own '
        'privacy policy applies there.',
  ),
  (
    'Changes to this policy',
    'If this policy changes, the new version will be shown here with a new '
        '"Last updated" date.',
  ),
];

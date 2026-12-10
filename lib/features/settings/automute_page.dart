import 'package:material_ui/material_ui.dart';

import '../../shared/widgets.dart';

/// Placeholder: automatic muting during lessons is not implemented.
class AutoMutePage extends StatelessWidget {
  const AutoMutePage({super.key});

  @override
  Widget build(BuildContext context) {
    void notAvailable() => showMessage(context, 'Coming soon.');

    return Scaffold(
      appBar: AppBar(title: const Text('Auto-mute')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Auto-mute'),
            subtitle: const Text(
              'Automatically silence the phone (except alarms) '
              'during lessons',
            ),
            onTap: notAvailable,
          ),
          ListTile(
            title: const Text('Auto-mute timing'),
            subtitle: const Text('Minutes before the lesson starts'),
            onTap: notAvailable,
          ),
          ListTile(
            title: const Text('Auto-mute mode'),
            subtitle: const Text('Silent or vibrate'),
            onTap: notAvailable,
          ),
        ],
      ),
    );
  }
}

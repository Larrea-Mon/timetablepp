import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The navigation drawer shared by the five top-level sections. Its entries
/// must stay in the same order as the shell branches in `router.dart`.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final StatefulNavigationShellState shell = StatefulNavigationShell.of(
      context,
    );
    return NavigationDrawer(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (index) {
        Navigator.of(context).pop(); // Close the drawer.
        shell.goBranch(index);
      },
      children: const [
        Padding(
          padding: EdgeInsets.fromLTRB(28, 16, 16, 16),
          child: Text(
            'Timetable++',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        NavigationDrawerDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text('Dashboard'),
        ),
        NavigationDrawerDestination(
          icon: Icon(Icons.calendar_today_outlined),
          selectedIcon: Icon(Icons.calendar_today),
          label: Text('Weekly view'),
        ),
        NavigationDrawerDestination(
          icon: Icon(Icons.school_outlined),
          selectedIcon: Icon(Icons.school),
          label: Text('Exams and Homework'),
        ),
        NavigationDrawerDestination(
          icon: Icon(Icons.flight_outlined),
          selectedIcon: Icon(Icons.flight),
          label: Text('Holidays'),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Divider(),
        ),
        NavigationDrawerDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: Text('Settings'),
        ),
      ],
    );
  }
}

/// Wraps the shell so Android Back on a section other than "Principal"
/// returns to "Principal" instead of closing the app.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: shell,
    );
  }
}

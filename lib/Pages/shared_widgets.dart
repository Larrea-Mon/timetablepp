import 'package:material_ui/material_ui.dart';
import 'package:timetablepp/Control/database_controller.dart';
import 'package:timetablepp/Control/main_controller.dart';
import 'package:timetablepp/Models/subject.dart';

/// Dropdown listing every subject. [onSelected] receives `null` when the
/// selection is cleared, so callers must not assume a subject was picked.
class SubjectDropdown extends StatelessWidget {
  const SubjectDropdown({
    super.key,
    required this.onSelected,
    this.initialSubject,
  });

  final ValueChanged<Subject?> onSelected;
  final Subject? initialSubject;

  @override
  Widget build(BuildContext context) {
    final List<Subject> subjects = DatabaseController().getAllSubjects();
    return DropdownMenu<int>(
      label: const Text('Asignatura'),
      initialSelection: initialSubject?.id,
      // Selecting from the list only: free text would not map to a subject.
      requestFocusOnTap: false,
      // Fill the available width instead of sizing to the longest name.
      expandedInsets: EdgeInsets.zero,
      dropdownMenuEntries: [
        for (final subject in subjects)
          DropdownMenuEntry<int>(
            value: subject.id,
            label: subject.name ?? '',
            labelWidget: Text(
              subject.name ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            leadingIcon: Icon(
              Icons.circle,
              color: MainController().getColorFromName(subject.color),
            ),
          ),
      ],
      onSelected: (id) {
        onSelected(subjects.where((subject) => subject.id == id).firstOrNull);
      },
    );
  }
}

/// Asks the user to confirm deleting [itemName]. Returns true only if they
/// confirm. [details] can explain side effects (e.g. cascading deletes).
Future<bool> confirmDelete(
  BuildContext context,
  String itemName, {
  String? details,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('¿Borrar "$itemName"?'),
      content: Text(details ?? 'Esta acción no se puede deshacer.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Borrar'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models/subject.dart';
import '../data/providers.dart';

/// Shows a short message at the bottom of the screen.
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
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
      title: Text('Delete "$itemName"?'),
      content: Text(details ?? 'This can\'t be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Asks for a whole number of at least [min]. Returns null if cancelled.
Future<int?> showNumberDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required int initialValue,
  int min = 1,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _NumberDialog(
      title: title,
      hint: hint,
      initialValue: initialValue,
      min: min,
    ),
  );
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({
    required this.title,
    required this.hint,
    required this.initialValue,
    required this.min,
  });

  final String title;
  final String hint;
  final int initialValue;
  final int min;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.initialValue}',
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final int? value = int.tryParse(_controller.text.trim());
    if (value == null || value < widget.min) {
      setState(() => _error = 'Enter a number of at least ${widget.min}.');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(hintText: widget.hint, errorText: _error),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: const Text('OK')),
      ],
    );
  }
}

/// Dropdown listing every subject. [onSelected] receives `null` when the
/// selection is cleared, so callers must not assume a subject was picked.
class SubjectDropdown extends ConsumerWidget {
  const SubjectDropdown({
    super.key,
    required this.onSelected,
    this.initialSubjectId,
  });

  final ValueChanged<Subject?> onSelected;
  final int? initialSubjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Subject> subjects =
        ref.watch(subjectsProvider).value ?? const [];
    return DropdownMenu<int>(
      label: const Text('Subject'),
      initialSelection: initialSubjectId,
      // Selecting from the list only: free text would not map to a subject.
      requestFocusOnTap: false,
      // Fill the available width instead of sizing to the longest name, which
      // could overflow its parent.
      expandedInsets: EdgeInsets.zero,
      dropdownMenuEntries: [
        for (final subject in subjects)
          DropdownMenuEntry<int>(
            value: subject.id,
            label: subject.name,
            labelWidget: Text(
              subject.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            leadingIcon: Icon(Icons.circle, color: subject.color.color),
          ),
      ],
      onSelected: (id) {
        onSelected(subjects.where((subject) => subject.id == id).firstOrNull);
      },
    );
  }
}

/// Shows the subject colour palette. Returns null if cancelled.
Future<SubjectColor?> pickSubjectColor(
  BuildContext context,
  SubjectColor current,
) {
  return showDialog<SubjectColor>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Subject colour'),
      content: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final option in SubjectColor.values)
            InkResponse(
              onTap: () => Navigator.of(context).pop(option),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: option.color,
                child: option == current
                    ? const Icon(Icons.check, color: Colors.white)
                    : null,
              ),
            ),
        ],
      ),
    ),
  );
}

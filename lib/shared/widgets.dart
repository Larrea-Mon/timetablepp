import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/dates.dart';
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

/// The "Save" action of a form page's app bar. Uses the app bar's foreground
/// colour so it stays readable on coloured app bars.
class SaveAction extends StatelessWidget {
  const SaveAction({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: IconTheme.of(context).color,
          textStyle: Theme.of(context).textTheme.titleMedium,
        ),
        onPressed: onPressed,
        child: const Text('Save'),
      ),
    );
  }
}

/// Form field listing every subject. Shows an error under the field when no
/// subject is picked. [onSelected] receives `null` when nothing matches.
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
    return DropdownMenuFormField<int>(
      label: const Text('Subject'),
      initialSelection: initialSubjectId,
      validator: (id) => id == null ? 'Pick a subject.' : null,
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
                    ? Icon(Icons.check, color: option.onColor)
                    : null,
              ),
            ),
        ],
      ),
    ),
  );
}

/// A read-only form field that opens a date picker when tapped.
class DateFormField extends FormField<DateTime> {
  DateFormField({
    super.key,
    required String label,
    required ValueChanged<DateTime> onChanged,
    super.initialValue,
    super.validator,
    Widget? icon,

    /// Date the picker opens on while the field is still empty.
    DateTime? Function()? pickerFallback,
  }) : super(
         builder: (field) {
           Future<void> pick() async {
             final DateTime? picked = await pickDate(
               field.context,
               initial: field.value ?? pickerFallback?.call(),
             );
             if (picked == null) return;
             field.didChange(picked);
             onChanged(picked);
           }

           return InkWell(
             onTap: pick,
             child: InputDecorator(
               isEmpty: field.value == null,
               decoration: InputDecoration(
                 labelText: label,
                 icon: icon,
                 suffixIcon: const Icon(Icons.calendar_today),
                 errorText: field.errorText,
               ),
               child: Text(field.value == null ? '' : formatDate(field.value)),
             ),
           );
         },
       );
}

/// Small coloured title above a group of items, as in Material 3 lists.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

/// Large icon and message shown in place of an empty list.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: color),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// Circle in the subject's colour showing its abbreviation.
class SubjectAvatar extends StatelessWidget {
  const SubjectAvatar({super.key, required this.subject});

  final Subject? subject;

  @override
  Widget build(BuildContext context) {
    final Subject? subject = this.subject;
    if (subject == null) {
      return const CircleAvatar(child: Icon(Icons.help_outline));
    }
    final String text = subject.abbreviation.isNotEmpty
        ? subject.abbreviation
        : subject.name.characters.first.toUpperCase();
    return CircleAvatar(
      backgroundColor: subject.color.color,
      foregroundColor: subject.color.onColor,
      child: FittedBox(
        child: Padding(padding: const EdgeInsets.all(4), child: Text(text)),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../data/models/event.dart';
import '../../data/models/subject.dart';
import '../../data/providers.dart';
import '../../shared/widgets.dart';

/// Creates an exam or homework, or edits the event with [eventId].
class EventFormPage extends ConsumerStatefulWidget {
  const EventFormPage({
    super.key,
    this.eventId,
    this.initialType = EventType.exam,
  });

  final int? eventId;

  /// Type preselected when creating a new event.
  final EventType initialType;

  @override
  ConsumerState<EventFormPage> createState() => _EventFormPageState();
}

class _EventFormPageState extends ConsumerState<EventFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final Event? _existing = widget.eventId == null
      ? null
      : ref.read(repositoryProvider).getEvent(widget.eventId!);

  late final _name = TextEditingController(text: _existing?.name);
  late final _notes = TextEditingController(text: _existing?.notes);
  late Subject? _subject = _existing?.subject.target;
  late DateTime? _date = _existing?.date;
  late EventType _type = _existing?.type ?? widget.initialType;

  bool get _isEditing => widget.eventId != null;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final DateTime? date = _date;
    final Subject? subject = _subject;
    if (date == null) {
      showMessage(context, 'Pick a date for the event.');
      return;
    }
    if (subject == null) {
      showMessage(context, 'Every event needs a subject.');
      return;
    }
    final Event event = _existing ?? Event(name: '', date: date);
    event
      ..name = _name.text.trim()
      ..notes = _notes.text.trim()
      ..date = date
      ..type = _type
      ..subject.target = subject;
    ref.read(repositoryProvider).saveEvent(event);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, _existing!.name) || !mounted) return;
    ref.read(repositoryProvider).deleteEvent(_existing.id);
    Navigator.of(context).pop();
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exams and homework'),
        content: const Text(
          'Adding exams and homework lets the app remind you as their due '
          'dates approach.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing && _existing == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('This event no longer exists.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit event' : 'New event'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete),
              onPressed: _delete,
            ),
          IconButton(
            tooltip: 'Help',
            icon: const Icon(Icons.info),
            onPressed: _showHelp,
          ),
          IconButton(
            tooltip: 'Save',
            icon: Icon(_isEditing ? Icons.save_as : Icons.save),
            onPressed: _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SegmentedButton<EventType>(
              segments: const [
                ButtonSegment(
                  value: EventType.exam,
                  label: Text('Exam'),
                  icon: Icon(Icons.school_outlined),
                ),
                ButtonSegment(
                  value: EventType.homework,
                  label: Text('Homework'),
                  icon: Icon(Icons.menu_book),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) =>
                  setState(() => _type = selection.first),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Event name',
                icon: Icon(Icons.sort),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Give the event a name.'
                  : null,
            ),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(
                labelText: 'Notes',
                icon: Icon(Icons.info),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: null,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(_date == null ? 'Event date' : formatDate(_date)),
              onTap: () async {
                final picked = await pickDate(context, initial: _date);
                if (picked != null) setState(() => _date = picked);
              },
            ),
            const SizedBox(height: 12),
            SubjectDropdown(
              initialSubjectId: _subject?.id,
              onSelected: (subject) => _subject = subject,
            ),
          ],
        ),
      ),
    );
  }
}

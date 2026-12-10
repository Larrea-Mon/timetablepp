import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/holiday.dart';
import '../../data/providers.dart';
import '../../shared/widgets.dart';

/// Creates a holiday, or edits the one with [holidayId].
class HolidayFormPage extends ConsumerStatefulWidget {
  const HolidayFormPage({super.key, this.holidayId});

  final int? holidayId;

  @override
  ConsumerState<HolidayFormPage> createState() => _HolidayFormPageState();
}

class _HolidayFormPageState extends ConsumerState<HolidayFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final Holiday? _existing = widget.holidayId == null
      ? null
      : ref.read(repositoryProvider).getHoliday(widget.holidayId!);

  late final _name = TextEditingController(text: _existing?.name);
  late DateTime? _start = _existing?.start;
  late DateTime? _end = _existing?.end;

  bool get _isEditing => widget.holidayId != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final DateTime? start = _start;
    final DateTime? end = _end;
    // Both are checked by their form fields' validators.
    if (start == null || end == null) return;
    final Holiday holiday =
        _existing ?? Holiday(name: '', start: start, end: end);
    holiday
      ..name = _name.text.trim()
      ..start = start
      ..end = end;
    ref.read(repositoryProvider).saveHoliday(holiday);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (!await confirmDelete(context, _existing!.name) || !mounted) return;
    ref.read(repositoryProvider).deleteHoliday(_existing.id);
    Navigator.of(context).pop();
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Holidays'),
        content: const Text(
          'During a holiday, Timetable++ won\'t remind you about your lessons.\n'
          'You will still get reminders for homework and exams.',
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
        body: const Center(child: Text('This holiday no longer exists.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? _existing!.name : 'New holiday'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          IconButton(
            tooltip: 'Help',
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelp,
          ),
          SaveAction(onPressed: _save),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Name *',
                icon: Icon(Icons.label_outline),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Give the holiday a name.'
                  : null,
            ),
            const SizedBox(height: 12),
            DateFormField(
              label: 'First day *',
              icon: const Icon(Icons.event),
              initialValue: _start,
              onChanged: (date) => _start = date,
              validator: (date) => date == null ? 'Pick a date.' : null,
            ),
            const SizedBox(height: 12),
            DateFormField(
              label: 'Last day *',
              icon: const Icon(Icons.event_available),
              initialValue: _end,
              // Open on the first day so short holidays need fewer taps.
              pickerFallback: () => _start,
              onChanged: (date) => _end = date,
              validator: (date) {
                if (date == null) return 'Pick a date.';
                final DateTime? start = _start;
                if (start != null && date.isBefore(start)) {
                  return 'Can\'t be before the first day.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}

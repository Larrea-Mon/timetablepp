import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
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
    if (start == null || end == null) {
      showMessage(context, 'A holiday needs a start and an end date.');
      return;
    }
    if (start.isAfter(end)) {
      showMessage(context, 'The start date must be before the end date.');
      return;
    }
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
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Holiday name',
                icon: Icon(Icons.sort),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Give the holiday a name.'
                  : null,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(_start == null ? 'Start' : formatDate(_start)),
              onTap: () async {
                final picked = await pickDate(context, initial: _start);
                if (picked != null) setState(() => _start = picked);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month_outlined),
              title: Text(_end == null ? 'End' : formatDate(_end)),
              onTap: () async {
                // Default to the start date so short holidays need fewer taps.
                final picked = await pickDate(context, initial: _end ?? _start);
                if (picked != null) setState(() => _end = picked);
              },
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/weekdays.dart';
import '../../data/models/lesson.dart';
import '../../data/models/subject.dart';
import '../../data/providers.dart';
import '../../shared/widgets.dart';

/// Creates a lesson, or edits the one with [lessonId].
class LessonFormPage extends ConsumerStatefulWidget {
  const LessonFormPage({super.key, this.lessonId});

  final int? lessonId;

  @override
  ConsumerState<LessonFormPage> createState() => _LessonFormPageState();
}

class _LessonFormPageState extends ConsumerState<LessonFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final Lesson? _existing = widget.lessonId == null
      ? null
      : ref.read(repositoryProvider).getLesson(widget.lessonId!);

  late Subject? _subject = _existing?.subject.target;
  late int _weekday = _existing?.weekday ?? DateTime.monday;
  late int _startMinute = _existing?.startMinute ?? 10 * 60;
  late int _endMinute = _existing?.endMinute ?? 11 * 60;

  bool get _isEditing => widget.lessonId != null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final Subject? subject = _subject;
    // Checked by the subject field's validator.
    if (subject == null) return;
    final Lesson lesson =
        _existing ?? Lesson(weekday: _weekday, startMinute: 0, endMinute: 0);
    lesson
      ..weekday = _weekday
      ..startMinute = _startMinute
      ..endMinute = _endMinute
      ..subject.target = subject;
    ref.read(repositoryProvider).saveLesson(lesson);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      '${_existing!.subject.target?.name ?? 'this'} lesson',
    );
    if (!confirmed || !mounted) return;
    ref.read(repositoryProvider).deleteLesson(_existing.id);
    Navigator.of(context).pop();
  }

  Future<void> _pickTime({required bool start}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: minutesToTime(start ? _startMinute : _endMinute),
      initialEntryMode: TimePickerEntryMode.dial,
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _startMinute = timeToMinutes(picked);
      } else {
        _endMinute = timeToMinutes(picked);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing && _existing == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('This lesson no longer exists.')),
      );
    }
    final TextStyle? sectionStyle = Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: Theme.of(context).colorScheme.primary);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? _existing!.subject.target?.name ?? 'Lesson'
              : 'New lesson',
        ),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          SaveAction(onPressed: _save),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SubjectDropdown(
              initialSubjectId: _subject?.id,
              onSelected: (subject) => _subject = subject,
            ),
            const SizedBox(height: 24),
            Text('Day', style: sectionStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int day = 1; day <= 7; day++)
                  ChoiceChip(
                    label: Text(weekdayName(day).substring(0, 3)),
                    tooltip: weekdayName(day),
                    selected: _weekday == day,
                    onSelected: (_) => setState(() => _weekday = day),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Time', style: sectionStyle),
            const SizedBox(height: 8),
            FormField<void>(
              validator: (_) => _endMinute <= _startMinute
                  ? 'The lesson must end after it starts.'
                  : null,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _pickTime(start: true),
                        icon: const Icon(Icons.access_time),
                        label: Text('Start: ${formatMinutes(_startMinute)}'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _pickTime(start: false),
                        icon: const Icon(Icons.timelapse),
                        label: Text('End: ${formatMinutes(_endMinute)}'),
                      ),
                    ],
                  ),
                  if (field.errorText case final String error)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

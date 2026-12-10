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
  late final Lesson? _existing = widget.lessonId == null
      ? null
      : ref.read(repositoryProvider).getLesson(widget.lessonId!);

  late Subject? _subject = _existing?.subject.target;
  late int _weekday = _existing?.weekday ?? DateTime.monday;
  late int _startMinute = _existing?.startMinute ?? 10 * 60;
  late int _endMinute = _existing?.endMinute ?? 11 * 60;

  bool get _isEditing => widget.lessonId != null;

  void _save() {
    final Subject? subject = _subject;
    if (subject == null) {
      showMessage(context, 'Pick a subject.');
      return;
    }
    if (_endMinute <= _startMinute) {
      showMessage(context, 'The start time must be before the end time.');
      return;
    }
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
        ?.copyWith(color: Theme.of(context).colorScheme.secondary);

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
              icon: const Icon(Icons.delete),
              onPressed: _delete,
            ),
          IconButton(
            tooltip: 'Save',
            icon: Icon(_isEditing ? Icons.save_as : Icons.save),
            onPressed: _save,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SubjectDropdown(
            initialSubjectId: _subject?.id,
            onSelected: (subject) => _subject = subject,
          ),
          const SizedBox(height: 24),
          Text('Day', style: sectionStyle),
          Slider(
            value: _weekday.toDouble(),
            min: 1,
            max: 7,
            divisions: 6,
            label: weekdayName(_weekday),
            onChanged: (value) => setState(() => _weekday = value.toInt()),
          ),
          Center(child: Text(weekdayName(_weekday))),
          const SizedBox(height: 24),
          Text('Time', style: sectionStyle),
          const SizedBox(height: 8),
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
        ],
      ),
    );
  }
}

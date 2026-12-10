import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/subject.dart';
import '../../data/providers.dart';
import '../../shared/widgets.dart';

/// Creates a subject, or edits the one with [subjectId].
class SubjectFormPage extends ConsumerStatefulWidget {
  const SubjectFormPage({super.key, this.subjectId});

  final int? subjectId;

  @override
  ConsumerState<SubjectFormPage> createState() => _SubjectFormPageState();
}

class _SubjectFormPageState extends ConsumerState<SubjectFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final Subject? _existing = widget.subjectId == null
      ? null
      : ref.read(repositoryProvider).getSubject(widget.subjectId!);

  late final _name = TextEditingController(text: _existing?.name);
  late final _abbreviation = TextEditingController(
    text: _existing?.abbreviation,
  );
  late final _teacher = TextEditingController(text: _existing?.teacher);
  late final _place = TextEditingController(text: _existing?.place);
  late SubjectColor _color = _existing?.color ?? SubjectColor.sky;

  bool get _isEditing => widget.subjectId != null;

  @override
  void dispose() {
    _name.dispose();
    _abbreviation.dispose();
    _teacher.dispose();
    _place.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final Subject subject = _existing ?? Subject(name: '');
    subject
      ..name = _name.text.trim()
      ..abbreviation = _abbreviation.text.trim()
      ..teacher = _teacher.text.trim()
      ..place = _place.text.trim()
      ..color = _color;
    ref.read(repositoryProvider).saveSubject(subject);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      _existing!.name,
      details:
          'All of its lessons, homework and exams will be deleted too. '
          'This can\'t be undone.',
    );
    if (!confirmed || !mounted) return;
    ref.read(repositoryProvider).deleteSubject(_existing.id);
    Navigator.of(context).pop();
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Subjects'),
        content: const Text(
          'Subjects are the building blocks of your timetable. Pick a colour '
          'and fill in the details. The abbreviation can be at most 4 '
          'letters long.',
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
      return const _MissingSubjectPage();
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _color.color,
        foregroundColor: _color.onColor,
        title: Text(_isEditing ? _existing!.name : 'New subject'),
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
                  ? 'Give the subject a name.'
                  : null,
            ),
            TextFormField(
              controller: _abbreviation,
              decoration: const InputDecoration(
                labelText: 'Abbreviation',
                helperText: 'Shown in the weekly view',
                icon: Icon(Icons.short_text),
              ),
              // The week view cells are narrow.
              maxLength: 4,
            ),
            TextFormField(
              controller: _teacher,
              decoration: const InputDecoration(
                labelText: 'Teacher',
                icon: Icon(Icons.co_present_outlined),
              ),
            ),
            TextFormField(
              controller: _place,
              decoration: const InputDecoration(
                labelText: 'Room',
                icon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Colour'),
              trailing: CircleAvatar(backgroundColor: _color.color),
              onTap: () async {
                final picked = await pickSubjectColor(context, _color);
                if (picked != null) setState(() => _color = picked);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MissingSubjectPage extends StatelessWidget {
  const _MissingSubjectPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const Center(child: Text('This subject no longer exists.')),
    );
  }
}

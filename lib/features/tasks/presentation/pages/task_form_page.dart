import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/input_style.dart';
import '../../../../core/utils/date_helpers.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../utils/priority_style.dart';

/// Create a task, or edit one when [task] is given.
class TaskFormPage extends ConsumerStatefulWidget {
  const TaskFormPage({super.key, this.task});

  final Task? task;

  @override
  ConsumerState<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends ConsumerState<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late DateTime _due;
  late Priority _priority;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title = TextEditingController(text: task?.title ?? '');
    _description = TextEditingController(text: task?.description ?? '');
    _due = task?.dueDate ?? dateOnly(DateTime.now());
    _priority = task?.priority ?? Priority.medium;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final earliest = DateTime(now.year - 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: _due.isBefore(earliest) ? _due : earliest,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _due = dateOnly(picked));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final existing = widget.task;
    final task = Task(
      id: existing?.id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      dueDate: _due,
      priority: _priority,
      isCompleted: existing?.isCompleted ?? false,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final controller = ref.read(taskControllerProvider.notifier);
final ok = existing == null ? await controller.add(task) : await controller.edit(task);    if (ok && mounted) Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await ref.read(taskControllerProvider.notifier).delete(widget.task!.id);
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(taskControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit task' : 'New task'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Delete task',
              icon: const Icon(Icons.delete_outline),
              onPressed: saving ? null : _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _title,
                    enabled: !saving,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: appInputDecoration(context,
                        label: 'Title', icon: Icons.title_rounded),
                    validator: (v) => Validators.requiredText(v, label: 'title', max: 80),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _description,
                    enabled: !saving,
                    minLines: 3,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: appInputDecoration(context,
                        label: 'Description (optional)', icon: Icons.notes_rounded),
                    validator: (v) =>
                        Validators.maxLength(v, label: 'description', max: 500),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: saving ? null : _pickDate,
                    child: InputDecorator(
                      decoration: appInputDecoration(context,
                          label: 'Due date', icon: Icons.event_rounded),
                      child: Text(DateFormat('EEE, d MMM y').format(_due)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Priority', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<Priority>(
                      showSelectedIcon: false,
                      segments: [
                        for (final p in Priority.values)
                          ButtonSegment(
                            value: p,
                            label: Text(p.label),
                            icon: Icon(Icons.flag_rounded, color: priorityColor(p)),
                          ),
                      ],
                      selected: {_priority},
                      onSelectionChanged: saving
                          ? null
                          : (s) => setState(() => _priority = s.first),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: saving ? null : _save,
                      child: saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            )
                          : Text(_isEdit ? 'Save changes' : 'Create task'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

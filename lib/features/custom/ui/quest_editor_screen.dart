import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_di/just_di.dart';

import '../../../app/theme/app_spacing.dart';
import '../data/quest.dart';
import '../state/custom_controller.dart';

/// Create a new custom quest or edit an existing one.
class QuestEditorScreen extends StatefulWidget {
  const QuestEditorScreen({super.key, this.existing});

  final Quest? existing;

  @override
  State<QuestEditorScreen> createState() => _QuestEditorScreenState();
}

class _QuestEditorScreenState extends State<QuestEditorScreen> {
  final CustomController _controller = JustDi.get<CustomController>();
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _description = TextEditingController();
  final List<TextEditingController> _milestones = List.generate(
    3,
    (_) => TextEditingController(),
  );

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final quest = widget.existing;
    if (quest != null) {
      _title.text = quest.title;
      _description.text = quest.description;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    for (final controller in _milestones) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isEditing) {
      await _controller.updateQuest(
        widget.existing!.copyWith(
          title: _title.text.trim(),
          description: _description.text.trim(),
        ),
      );
    } else {
      await _controller.addQuest(
        Quest(title: _title.text.trim(), description: _description.text.trim()),
        _milestones.map((controller) => controller.text).toList(),
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit quest' : 'New quest')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            96,
          ),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Quest title',
                hintText: 'e.g. Learn guitar solos',
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Give the quest a title'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _description,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What does success look like?',
              ),
            ),
            if (!_isEditing) ...[
              const SizedBox(height: AppSpacing.lg),
              const Text('Starter milestones'),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < _milestones.length; i++) ...[
                TextFormField(
                  controller: _milestones[i],
                  decoration: InputDecoration(
                    labelText: 'Milestone ${i + 1}',
                    hintText: 'Optional',
                  ),
                ),
                if (i < _milestones.length - 1)
                  const SizedBox(height: AppSpacing.md),
              ],
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Create quest'),
            ),
          ],
        ),
      ),
    );
  }
}

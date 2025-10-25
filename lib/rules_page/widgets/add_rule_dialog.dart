import 'package:flutter/material.dart';
import 'package:rules_app/rules_page/data/processing_rule.dart';

class AddRuleDialog extends StatefulWidget {
  final Function(ProcessingRule) onSave;

  const AddRuleDialog({super.key, required this.onSave});

  @override
  State<AddRuleDialog> createState() => _AddRuleDialogState();
}

class _AddRuleDialogState extends State<AddRuleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _ruleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _ruleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveRule() {
    if (_formKey.currentState!.validate()) {
      final newRule = ProcessingRule(
        rule: _ruleController.text.trim(),
        description: _descriptionController.text.trim(),
        isActive: true,
        execOrder: 1,
      );

      widget.onSave(newRule);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Добавить новое правило',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _ruleController,
                decoration: const InputDecoration(
                  labelText: 'Правило *',
                  hintText: 'Например: amount > 500000',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите правило';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Описание правила *',
                  hintText: 'Например: Проверка суммы',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите описание правила';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: _saveRule,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}
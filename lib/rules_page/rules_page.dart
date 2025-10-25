// screens/rules_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rules_app/rules_page/bloc/rules_page_bloc.dart';
import 'package:rules_app/rules_page/data/processing_rule.dart';
import 'package:rules_app/rules_page/widgets/add_rule_dialog.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  void _showAddRuleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AddRuleDialog(
          onSave: (newRule) {
            context.read<RuleBloc>().add(CreateRuleEvent(rule: newRule));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Правило "${newRule.description}" добавлено'),
                backgroundColor: Colors.green,
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Правила обработки'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<RuleBloc>().add(LoadRulesEvent());
            },
          ),
        ],
      ),
      body: BlocConsumer<RuleBloc, RuleState>(
        listener: (context, state) {
          state.rulesState.mapOrElse(
            error: (error, stackTrace) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Ошибка: $error'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            orElse: () {},
          );
        },
        builder: (context, state) {
          return state.rulesState.map(
            initial: () => const RulesInitialWidget(),
            loading: (data) => RulesLoadingWidget(rules: data),
            success: (rules) => RulesSuccessWidget(rules: rules),
            error: (error, stackTrace) => RulesErrorWidget(
              error: error,
              stackTrace: stackTrace,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRuleDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class RulesInitialWidget extends StatelessWidget {
  const RulesInitialWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.list_alt, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Загрузите список правил',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Нажмите кнопку "+" чтобы добавить первое правило',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class RulesLoadingWidget extends StatelessWidget {
  final List<ProcessingRule>? rules;

  const RulesLoadingWidget({super.key, this.rules});

  @override
  Widget build(BuildContext context) {
    if (rules != null && rules!.isNotEmpty) {
      return Stack(
        children: [
          RulesListWidget(rules: rules!),
          const Center(
            child: CircularProgressIndicator(),
          ),
        ],
      );
    }
    
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}

class RulesSuccessWidget extends StatelessWidget {
  final List<ProcessingRule> rules;

  const RulesSuccessWidget({super.key, required this.rules});

  @override
  Widget build(BuildContext context) {
    if (rules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.list_alt, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Правила отсутствуют',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                // Используем FloatingActionButton из родительского виджета
                // или можно передать callback через конструктор
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Используйте кнопку "+" для добавления правила'),
                  ),
                );
              },
              child: const Text('Добавить первое правило'),
            ),
          ],
        ),
      );
    }

    return RulesListWidget(rules: rules);
  }
}

class RulesErrorWidget extends StatelessWidget {
  final Object error;
  final StackTrace stackTrace;

  const RulesErrorWidget({
    super.key,
    required this.error,
    required this.stackTrace,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Ошибка загрузки: $error',
            style: const TextStyle(fontSize: 16, color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  context.read<RuleBloc>().add(LoadRulesEvent());
                },
                child: const Text('Повторить'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Используйте кнопку "+" для добавления правила'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Добавить правило'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RulesListWidget extends StatelessWidget {
  final List<ProcessingRule> rules;

  const RulesListWidget({super.key, required this.rules});

  @override
  Widget build(BuildContext context) {
    final sortedRules = List<ProcessingRule>.from(rules)
      ..sort((a, b) => a.execOrder.compareTo(b.execOrder));

    return RefreshIndicator(
      onRefresh: () async {
        context.read<RuleBloc>().add(LoadRulesEvent());
      },
      child: ListView.builder(
        itemCount: sortedRules.length,
        itemBuilder: (context, index) {
          final rule = sortedRules[index];
          return RuleItemWidget(rule: rule);
        },
      ),
    );
  }
}

class RuleItemWidget extends StatelessWidget {
  final ProcessingRule rule;

  const RuleItemWidget({super.key, required this.rule});

  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Удалить правило?'),
          content: Text('Вы уверены, что хотите удалить правило "${rule.description}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.read<RuleBloc>().add(
                  DeleteRuleEvent(ruleId: rule.execOrder.toInt()),
                );
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: rule.isActive ? Colors.green : Colors.grey,
          child: Icon(
            rule.isActive ? Icons.check : Icons.close,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          rule.description,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: rule.isActive ? Colors.black : Colors.grey,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              rule.rule,
              style: TextStyle(
                fontFamily: 'Monospace',
                color: rule.isActive ? Colors.black87 : Colors.grey,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close, color: Colors.red),
          onPressed: () => _showDeleteConfirmationDialog(context),
        ),
      ),
    );
  }
}
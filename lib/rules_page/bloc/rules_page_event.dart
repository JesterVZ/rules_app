part of 'rules_page_bloc.dart';

@immutable
sealed class RuleEvent {}

class LoadRulesEvent extends RuleEvent {}

class RefreshRules extends RuleEvent {}

class CreateRuleEvent extends RuleEvent {
  final ProcessingRule rule;

  CreateRuleEvent({required this.rule});
}

class DeleteRuleEvent extends RuleEvent {
  final int ruleId;

  DeleteRuleEvent({required this.ruleId});
}
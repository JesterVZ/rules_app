part of 'rules_page_bloc.dart';

class RuleState {
  final AsyncState<List<ProcessingRule>> rulesState;

  const RuleState({
    required this.rulesState,
  });

  RuleState copyWith({
    AsyncState<List<ProcessingRule>>? rulesState,
  }) {
    return RuleState(
      rulesState: rulesState ?? this.rulesState,
    );
  }

  factory RuleState.initial() {
    return RuleState(
      rulesState: const AsyncState.initial(),
    );
  }
}
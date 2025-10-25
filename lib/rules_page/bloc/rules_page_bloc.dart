import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:rules_app/core/async_state.dart';
import 'package:rules_app/rules_page/data/processing_rule.dart';
import 'package:rules_app/rules_page/domain/rule_repository.dart';

part 'rules_page_event.dart';
part 'rules_page_state.dart';

class RuleBloc extends Bloc<RuleEvent, RuleState> {
  final RuleRepository ruleRepository;

  RuleBloc({required this.ruleRepository}) : super(RuleState.initial()) {
    on<LoadRulesEvent>(_onLoadRules);
    on<CreateRuleEvent>(_onCreateRule);
    on<DeleteRuleEvent>(_onDeleteRule);
    on<RefreshRules>(_onRefreshRule);
  }

  Future<void> _onLoadRules(
    LoadRulesEvent event,
    Emitter<RuleState> emit,
  ) async {
    emit(state.copyWith(rulesState: const AsyncState.loading()));

    try {
      final rules = await ruleRepository.getRules();
      emit(state.copyWith(rulesState: AsyncState.success(rules)));
    } catch (error, stackTrace) {
      emit(
        state.copyWith(
          rulesState: AsyncState.error(error: error, stackTrace: stackTrace),
        ),
      );
    }
  }

  Future<void> _onDeleteRule(
    DeleteRuleEvent event,
    Emitter<RuleState> emit,
  ) async {
    final currentRules = state.rulesState.dataOrNull;
    if (currentRules != null) {
      final updatedRules = List<ProcessingRule>.from(currentRules)
        ..removeWhere((rule) => rule.execOrder.toInt() == event.ruleId);

      emit(state.copyWith(rulesState: AsyncState.success(updatedRules)));
    }

    try {
      await ruleRepository.deleteRule(event.ruleId);
      add(LoadRulesEvent());
    } catch (error, stackTrace) {
      if (currentRules != null) {
        emit(state.copyWith(rulesState: AsyncState.success(currentRules)));
      }
      emit(
        state.copyWith(
          rulesState: AsyncState.error(error: error, stackTrace: stackTrace),
        ),
      );
    }
  }

  Future<void> _onCreateRule(
    CreateRuleEvent event,
    Emitter<RuleState> emit,
  ) async {
    try {
      final currentRules = state.rulesState.dataOrNull;
      if (currentRules != null) {
        emit(state.copyWith(rulesState: AsyncState.loading(currentRules)));
      }
      await ruleRepository.createRule(event.rule);
      add(LoadRulesEvent());
    } catch (error, stackTrace) {
      emit(
        state.copyWith(
          rulesState: AsyncState.error(error: error, stackTrace: stackTrace),
        ),
      );
    }
  }

  Future<void> _onRefreshRule(
    RefreshRules event,
    Emitter<RuleState> emit,
  ) async {
    try {
      await ruleRepository.refreshRules();
    } catch (e, st) {
      emit(
        state.copyWith(
          rulesState: AsyncState.error(error: e, stackTrace: st),
        ),
      );
    }
  }
}

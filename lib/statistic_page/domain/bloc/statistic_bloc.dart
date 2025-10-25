import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:rules_app/core/async_state.dart';
import 'package:rules_app/statistic_page/data/transaction_statistics.dart';
import 'package:rules_app/statistic_page/domain/statistic_repository.dart';

part 'statistic_event.dart';

class StatisticsBloc extends Bloc<StatisticsEvent, AsyncState<List<TransactionStatistics>>> {
  final StatisticsRepository statisticsRepository;

  StatisticsBloc({required this.statisticsRepository}) 
      : super(const AsyncState.initial()) {
    on<LoadStatisticsEvent>(_onLoadStatistics);
  }

  Future<void> _onLoadStatistics(
    LoadStatisticsEvent event,
    Emitter<AsyncState<List<TransactionStatistics>>> emit,
  ) async {
    emit(const AsyncState.loading());

    try {
      final statistics = await statisticsRepository.getStatistics();
      emit(AsyncState.success(statistics));
    } catch (error, stackTrace) {
      emit(AsyncState.error(error: error, stackTrace: stackTrace));
    }
  }
}
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:rules_app/core/async_state.dart';
import 'package:rules_app/transaction_page/data/transaction.dart';
import 'package:rules_app/transaction_page/domain/transaction_repository.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, AsyncState<TransactionResponse>> {
  final TransactionRepository transactionRepository;
  int _currentPage = 0;
  bool _hasReachedMax = false;

  TransactionBloc({required this.transactionRepository}) 
      : super(const AsyncState.initial()) {
    on<LoadTransactionsEvent>(_onLoadTransactions);
    on<LoadMoreTransactionsEvent>(_onLoadMoreTransactions);
  }

  Future<void> _onLoadTransactions(
    LoadTransactionsEvent event,
    Emitter<AsyncState<TransactionResponse>> emit,
  ) async {
    emit(const AsyncState.loading());

    try {
      final response = await transactionRepository.getTransactions(isFraud: event.isFraud, page: 0, size: 10);
      _currentPage = 0;
      _hasReachedMax = response.last;
      emit(AsyncState.success(response));
    } catch (error, stackTrace) {
      emit(AsyncState.error(error: error, stackTrace: stackTrace));
    }
  }

  Future<void> _onLoadMoreTransactions(
    LoadMoreTransactionsEvent event,
    Emitter<AsyncState<TransactionResponse>> emit,
  ) async {
    if (_hasReachedMax) return;

    final currentState = state;
    if (currentState is! AsyncSuccess<TransactionResponse>) return;

    try {
      final nextPage = _currentPage + 1;
      final response = await transactionRepository.getTransactions(page: nextPage, size: 10);
      
      _currentPage = nextPage;
      _hasReachedMax = response.last;

      // Объединяем текущие транзакции с новыми
      final currentTransactions = currentState.data.content;
      final newTransactions = [...currentTransactions, ...response.content];
      
      final updatedResponse = TransactionResponse(
        content: newTransactions,
        totalPages: response.totalPages,
        totalElements: response.totalElements,
        size: response.size,
        number: nextPage,
        last: response.last,
        first: response.first,
        empty: response.empty,
      );

      emit(AsyncState.success(updatedResponse));
    } catch (error, stackTrace) {
      // Не меняем состояние при ошибке загрузки следующей страницы
    }
  }
}
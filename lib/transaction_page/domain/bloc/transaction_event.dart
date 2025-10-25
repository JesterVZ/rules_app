part of 'transaction_bloc.dart';

@immutable
sealed class TransactionEvent {}

class LoadTransactionsEvent extends TransactionEvent {
  LoadTransactionsEvent({required this.isFraud});
  final bool isFraud;
}

class LoadMoreTransactionsEvent extends TransactionEvent {
  LoadMoreTransactionsEvent({required this.isFraud});
   final bool isFraud;
}
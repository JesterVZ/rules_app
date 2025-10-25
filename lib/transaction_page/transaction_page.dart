import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rules_app/core/async_state.dart';
import 'package:rules_app/transaction_page/data/transaction.dart';
import 'package:rules_app/transaction_page/domain/bloc/transaction_bloc.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({required this.isFraud, super.key});
  final bool isFraud;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(LoadTransactionsEvent(isFraud: widget.isFraud,));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Все транзакции'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<TransactionBloc>().add(LoadTransactionsEvent(isFraud: widget.isFraud,));
            },
          ),
        ],
      ),
      body: BlocBuilder<TransactionBloc, AsyncState<TransactionResponse>>(
        builder: (context, state) {
          return state.map(
            initial: () => const TransactionsInitialWidget(),
            loading: (data) => const TransactionsLoadingWidget(),
            success: (response) => TransactionsSuccessWidget(response: response, isFraud: widget.isFraud,),
            error: (error, stackTrace) => TransactionsErrorWidget(
              error: error,
              stackTrace: stackTrace,
            ),
          );
        },
      ),
    );
  }
}

class TransactionsSuccessWidget extends StatelessWidget {
  final TransactionResponse response;
  final bool isFraud;

  const TransactionsSuccessWidget({
    super.key,
    required this.response,
    required this.isFraud,
  });

  @override
  Widget build(BuildContext context) {
    if (response.content.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.list, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Транзакции не найдены',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return TransactionsListWidget(
      transactions: response.content,
      hasReachedMax: response.last,
      isFraud: isFraud,
    );
  }
}

class TransactionsListWidget extends StatelessWidget {
  final List<Transaction> transactions;
  final bool hasReachedMax;
  final bool isFraud;

  const TransactionsListWidget({
    super.key,
    required this.transactions,
    required this.hasReachedMax,
    required this.isFraud,
  });

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo is ScrollEndNotification &&
            scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          context.read<TransactionBloc>().add(LoadMoreTransactionsEvent(isFraud: isFraud));
        }
        return false;
      },
      child: ListView.builder(
        itemCount: transactions.length + 1, // +1 для индикатора загрузки
        itemBuilder: (context, index) {
          if (index < transactions.length) {
            final transaction = transactions[index];
            return TransactionItemWidget(transaction: transaction);
          } else {
            return _buildLoadMoreIndicator(hasReachedMax);
          }
        },
      ),
    );
  }

  Widget _buildLoadMoreIndicator(bool hasReachedMax) {
    if (hasReachedMax) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: Text('Все транзакции загружены'),
        ),
      );
    } else {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
  }
}

class TransactionItemWidget extends StatelessWidget {
  final Transaction transaction;

  const TransactionItemWidget({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: transaction.isFraud ? Colors.red : Colors.green,
          child: Icon(
            transaction.isFraud ? Icons.warning : Icons.check_circle,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          '${transaction.source} → ${transaction.destination}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Сумма: ${transaction.amount.toStringAsFixed(2)}'),
            Text('Тип: ${transaction.transactionType}'),
            Text('Время: ${_formatDateTime(transaction.transactionTime)}'),
            Text('ID: ${transaction.correlationId}'),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}.${dateTime.month.toString().padLeft(2, '0')}.${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

class TransactionsErrorWidget extends StatelessWidget {
  final Object error;
  final StackTrace stackTrace;

  const TransactionsErrorWidget({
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
        ],
      ),
    );
  }
}

class TransactionsLoadingWidget extends StatelessWidget {
  const TransactionsLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}

class TransactionsInitialWidget extends StatelessWidget {
  const TransactionsInitialWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.list, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Загрузите транзакции',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
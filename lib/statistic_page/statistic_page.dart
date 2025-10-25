import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rules_app/core/async_state.dart';
import 'package:rules_app/statistic_page/data/transaction_statistics.dart';
import 'package:rules_app/statistic_page/domain/bloc/statistic_bloc.dart';
import 'package:rules_app/transaction_page/transaction_page.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Статистика транзакций'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<StatisticsBloc>().add(LoadStatisticsEvent());
            },
          ),
        ],
      ),
      body:
          BlocBuilder<StatisticsBloc, AsyncState<List<TransactionStatistics>>>(
            builder: (context, state) {
              return state.map(
                initial: () => const StatisticsInitialWidget(),
                loading: (data) => const StatisticsLoadingWidget(),
                success: (statistics) =>
                    StatisticsSuccessWidget(statistics: statistics),
                error: (error, stackTrace) =>
                    StatisticsErrorWidget(error: error, stackTrace: stackTrace),
              );
            },
          ),
    );
  }
}

class StatisticsInitialWidget extends StatelessWidget {
  const StatisticsInitialWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Загрузите статистику',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class StatisticsLoadingWidget extends StatelessWidget {
  const StatisticsLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class StatisticsErrorWidget extends StatelessWidget {
  final Object error;
  final StackTrace stackTrace;

  const StatisticsErrorWidget({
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
          ElevatedButton(
            onPressed: () {
              context.read<StatisticsBloc>().add(LoadStatisticsEvent());
            },
            child: const Text('Повторить'),
          ),
        ],
      ),
    );
  }
}

class StatisticsItemWidget extends StatelessWidget {
  final TransactionStatistics statistics;

  const StatisticsItemWidget({super.key, required this.statistics});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (context) => TransactionsScreen(isFraud: statistics.isFraud,))),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: statistics.isFraud ? Colors.red : Colors.green,
            child: Icon(
              statistics.isFraud ? Icons.warning : Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
          ),
          title: Text(
            statistics.isFraud
                ? 'Мошеннические транзакции'
                : 'Легитимные транзакции',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Количество: ${statistics.count}'),
              Text('Общая сумма: ${statistics.totalAmount.toStringAsFixed(2)}'),
            ],
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ),
    );
  }
}

class StatisticsListWidget extends StatelessWidget {
  final List<TransactionStatistics> statistics;

  const StatisticsListWidget({super.key, required this.statistics});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: statistics.length,
      itemBuilder: (context, index) {
        final stat = statistics[index];
        return StatisticsItemWidget(statistics: stat);
      },
    );
  }
}

class StatisticsSuccessWidget extends StatelessWidget {
  final List<TransactionStatistics> statistics;

  const StatisticsSuccessWidget({super.key, required this.statistics});

  @override
  Widget build(BuildContext context) {
    if (statistics.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Статистика отсутствует',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return StatisticsListWidget(statistics: statistics);
  }
}

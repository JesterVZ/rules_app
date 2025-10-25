import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:rules_app/home_page/home_page.dart';
import 'package:rules_app/rules_page/bloc/rules_page_bloc.dart';
import 'package:rules_app/rules_page/domain/rule_repository.dart';
import 'package:rules_app/statistic_page/domain/bloc/statistic_bloc.dart';
import 'package:rules_app/statistic_page/domain/statistic_repository.dart';
import 'package:rules_app/transaction_page/domain/bloc/transaction_bloc.dart';
import 'package:rules_app/transaction_page/domain/transaction_repository.dart';

void main() {
  runApp(
    Provider<http.Client>(
      create: (context) => http.Client(),
      child: Provider<RuleRepository>(
        create: (context) => RuleRepository(client: context.read()),
        child: Provider(
          create: (context) => StatisticsRepository(client: context.read(),),
          child: Provider(
            create: (context) => TransactionRepository(client: context.read()),
            child: BlocProvider<StatisticsBloc>(
              create: (context) => StatisticsBloc(statisticsRepository: context.read())..add(LoadStatisticsEvent()),
              child: BlocProvider<RuleBloc>(
                create: (context) =>
                    RuleBloc(ruleRepository: context.read())..add(LoadRulesEvent()),
                child: BlocProvider(
                  create: (context) => TransactionBloc(transactionRepository: context.read()),
                  child: const MyApp()),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Rules App',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

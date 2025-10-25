import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:rules_app/rules_page/bloc/rules_page_bloc.dart';
import 'package:rules_app/rules_page/domain/rule_repository.dart';
import 'package:rules_app/rules_page/rules_page.dart';

void main() {
  runApp(
    BlocProvider(
      create: (context) =>
          RuleBloc(ruleRepository: RuleRepository(client: http.Client(),),)..add(LoadRulesEvent()),
      child: const MyApp(),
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
      home: const RulesScreen(),
    );
  }
}

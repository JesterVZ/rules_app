import 'package:flutter/material.dart';
import 'package:rules_app/rules_page/rules_page.dart';
import 'package:rules_app/statistic_page/statistic_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Scaffold(
        appBar: AppBar(bottom: TabBar(tabs: [
                Tab(text: 'Правила'),
                Tab(text: 'Статистика'),
              ]),),
        body: TabBarView(children: [
          RulesScreen(),
          StatisticsScreen(),
        ]),
      ),
    );
  }
}
// repositories/statistics_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rules_app/statistic_page/data/transaction_statistics.dart';

class StatisticsRepository {
  static const String _baseUrl = 'http://185.255.134.103:8090/api/v1/transaction/stat';

  final http.Client client;

  StatisticsRepository({required this.client});

  Future<List<TransactionStatistics>> getStatistics() async {
    final response = await client.get(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => TransactionStatistics.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load statistics: ${response.statusCode}');
    }
  }
}
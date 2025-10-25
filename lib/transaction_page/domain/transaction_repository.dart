import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rules_app/transaction_page/data/transaction.dart';

class TransactionRepository {
  static const String _baseUrl = 'http://185.255.134.103:8090/api/v1/transaction';

  final http.Client client;

  TransactionRepository({required this.client});

  Future<TransactionResponse> getTransactions({
    bool isFraud = false,
    int page = 0,
    int size = 10,
  }) async {
    final params = {
      'isFraud': isFraud.toString(),
      'page': page.toString(),
      'size': size.toString(),
    };

    final uri = Uri.parse(_baseUrl).replace(queryParameters: params);
    
    final response = await client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return TransactionResponse.fromJson(jsonData);
    } else {
      throw Exception('Failed to load transactions: ${response.statusCode}');
    }
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rules_app/rules_page/data/processing_rule.dart';

class RuleRepository {
  static const String _baseUrl = 'http://185.255.134.103:8090/api/v1/processing-rule';

  final http.Client client;

  RuleRepository({required this.client});

  Future<List<ProcessingRule>> getRules() async {
    final response = await client.get(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ProcessingRule.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load rules: ${response.statusCode}');
    }
  }

  Future<ProcessingRule> createRule(ProcessingRule rule) async {
    final response = await client.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(rule.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return ProcessingRule.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create rule: ${response.statusCode}');
    }
  }

  Future<void> deleteRule(int id) async {
    final response = await client.delete(
      Uri.parse('$_baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete rule: ${response.statusCode}');
    }
  }

  Future<void> refreshRules() async {
    await client.post(
      Uri.parse('$_baseUrl/refresh'),
      headers: {'Content-Type': 'application/json'},
    );
  }
}
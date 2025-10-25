class Transaction {
  final int id;
  final String correlationId;
  final String source;
  final String destination;
  final double amount;
  final String transactionType;
  final DateTime transactionTime;
  final bool isFraud;
  final DateTime createTime;
  final DateTime updateTime;

  Transaction({
    required this.id,
    required this.correlationId,
    required this.source,
    required this.destination,
    required this.amount,
    required this.transactionType,
    required this.transactionTime,
    required this.isFraud,
    required this.createTime,
    required this.updateTime,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? 0,
      correlationId: json['correlationId'] ?? '',
      source: json['source'] ?? '',
      destination: json['destination'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      transactionType: json['transactionType'] ?? '',
      transactionTime: DateTime.parse(json['transactionTime'] ?? '2023-01-01T00:00:00.000'),
      isFraud: json['isFraud'] ?? false,
      createTime: DateTime.parse(json['createTime'] ?? '2023-01-01T00:00:00.000'),
      updateTime: DateTime.parse(json['updateTime'] ?? '2023-01-01T00:00:00.000'),
    );
  }

  @override
  String toString() {
    return 'Transaction(id: $id, amount: $amount, type: $transactionType, isFraud: $isFraud)';
  }
}

class TransactionResponse {
  final List<Transaction> content;
  final int totalPages;
  final int totalElements;
  final int size;
  final int number;
  final bool last;
  final bool first;
  final bool empty;

  TransactionResponse({
    required this.content,
    required this.totalPages,
    required this.totalElements,
    required this.size,
    required this.number,
    required this.last,
    required this.first,
    required this.empty,
  });

  factory TransactionResponse.fromJson(Map<String, dynamic> json) {
    final content = (json['content'] as List)
        .map((item) => Transaction.fromJson(item))
        .toList();

    return TransactionResponse(
      content: content,
      totalPages: json['totalPages'] ?? 0,
      totalElements: json['totalElements'] ?? 0,
      size: json['size'] ?? 0,
      number: json['number'] ?? 0,
      last: json['last'] ?? false,
      first: json['first'] ?? false,
      empty: json['empty'] ?? false,
    );
  }

  @override
  String toString() {
    return 'TransactionResponse(content: ${content.length}, page: $number, total: $totalElements)';
  }
}
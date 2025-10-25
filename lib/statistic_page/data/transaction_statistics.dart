class TransactionStatistics {
  final int count;
  final double totalAmount;
  final bool isFraud;

  TransactionStatistics({
    required this.count,
    required this.totalAmount,
    required this.isFraud,
  });

  factory TransactionStatistics.fromJson(Map<String, dynamic> json) {
    return TransactionStatistics(
      count: json['count'] ?? 0,
      totalAmount: (json['totalAmount'] ?? 0.0).toDouble(),
      isFraud: json['isFraud'] ?? false,
    );
  }

  @override
  String toString() {
    return 'TransactionStatistics(count: $count, totalAmount: $totalAmount, isFraud: $isFraud)';
  }
}
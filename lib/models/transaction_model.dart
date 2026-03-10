class TransactionModel {
  final String id;
  final String userId;
  final String txRef;
  final double amount;
  final String currency;
  final String status;
  final String? paymentMethod;
  final String gateway;
  final String? gatewayRef;
  final String? description;
  final String? payerEmail;
  final String? payerName;
  final DateTime createdAt;
  final DateTime? completedAt;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.txRef,
    required this.amount,
    required this.currency,
    required this.status,
    this.paymentMethod,
    required this.gateway,
    this.gatewayRef,
    this.description,
    this.payerEmail,
    this.payerName,
    required this.createdAt,
    this.completedAt,
  });

  bool get isSuccess => status == 'success';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      txRef: json['txRef'] ?? json['tx_ref'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      currency: json['currency'] ?? 'ETB',
      status: json['status'] ?? 'pending',
      paymentMethod: json['paymentMethod'] ?? json['payment_method'],
      gateway: json['gateway'] ?? 'chapa',
      gatewayRef: json['gatewayRef'] ?? json['gateway_ref'],
      description: json['description'],
      payerEmail: json['payerEmail'] ?? json['payer_email'],
      payerName: json['payerName'] ?? json['payer_name'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? json['created_at'] ?? '') ?? DateTime.now(),
      completedAt: json['completedAt'] != null || json['completed_at'] != null
          ? DateTime.tryParse(json['completedAt'] ?? json['completed_at'] ?? '')
          : null,
    );
  }
}

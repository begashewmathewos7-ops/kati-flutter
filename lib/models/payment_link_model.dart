class PaymentLinkModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final double amount;
  final String currency;
  final String slug;
  final bool isActive;
  final DateTime? expiresAt;
  final int? maxPayments;
  final int currentPayments;
  final DateTime createdAt;

  PaymentLinkModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.amount,
    required this.currency,
    required this.slug,
    required this.isActive,
    this.expiresAt,
    this.maxPayments,
    required this.currentPayments,
    required this.createdAt,
  });

  factory PaymentLinkModel.fromJson(Map<String, dynamic> json) {
    return PaymentLinkModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      currency: json['currency'] ?? 'ETB',
      slug: json['slug'] ?? '',
      isActive: json['isActive'] ?? json['is_active'] ?? true,
      expiresAt: json['expiresAt'] != null || json['expires_at'] != null
          ? DateTime.tryParse(json['expiresAt'] ?? json['expires_at'] ?? '')
          : null,
      maxPayments: json['maxPayments'] ?? json['max_payments'],
      currentPayments: json['currentPayments'] ?? json['current_payments'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] ?? json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}

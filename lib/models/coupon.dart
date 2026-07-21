class Coupon {
  final int id;
  final String code;
  final double paidPrice;
  final String status;
  final String? usedAt;
  final String createdAt;
  final Map<String, dynamic>? deal;

  Coupon({
    required this.id,
    required this.code,
    required this.paidPrice,
    required this.status,
    this.usedAt,
    required this.createdAt,
    this.deal,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id:        json['id'],
      code:      json['code'] ?? '',
      paidPrice: double.tryParse(json['paid_price'].toString()) ?? 0,
      status:    json['status'] ?? 'active',
      usedAt:    json['used_at'],
      createdAt: json['created_at'] ?? '',
      deal:      json['deal'] is Map ? Map<String, dynamic>.from(json['deal']) : null,
    );
  }
}

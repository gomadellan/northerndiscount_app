class Deal {
  final int id;
  final String title;
  final String slug;
  final String? shortDescription;
  final String? description;
  final String? image;
  final double originalPrice;
  final double discountedPrice;
  final double savings;
  final int discountPercent;
  final int quantityLeft;
  final int quantitySold;
  final String? companyName;
  final String status;
  final bool isFeatured;
  final Map<String, dynamic>? category;
  final Map<String, dynamic>? city;

  Deal({
    required this.id,
    required this.title,
    required this.slug,
    this.shortDescription,
    this.description,
    this.image,
    required this.originalPrice,
    required this.discountedPrice,
    required this.savings,
    required this.discountPercent,
    required this.quantityLeft,
    required this.quantitySold,
    this.companyName,
    required this.status,
    required this.isFeatured,
    this.category,
    this.city,
  });

  factory Deal.fromJson(Map<String, dynamic> json) {
    return Deal(
      id:               json['id'],
      title:            json['title'] ?? '',
      slug:             json['slug'] ?? '',
      shortDescription: json['short_description'],
      description:      json['description'],
      image:            json['image'],
      originalPrice:    double.tryParse(json['original_price'].toString()) ?? 0,
      discountedPrice:  double.tryParse(json['discounted_price'].toString()) ?? 0,
      savings:          double.tryParse(json['savings'].toString()) ?? 0,
      discountPercent:  json['discount_percent'] ?? 0,
      quantityLeft:     json['quantity_left'] ?? 0,
      quantitySold:     json['quantity_sold'] ?? 0,
      companyName:      json['company_name'],
      status:           json['status'] ?? 'active',
      isFeatured:       json['is_featured'] == true || json['is_featured'] == 1,
      category:         json['category'] is Map ? Map<String, dynamic>.from(json['category']) : null,
      city:             json['city'] is Map ? Map<String, dynamic>.from(json['city']) : null,
    );
  }

  double get totalWithTax => discountedPrice * 1.13;
}

class ProductDto {
  final int? id;
  final String name;
  final double price;
  final String? category;
  final String? subcategory;
  final int? quantity;
  final int? receiptId;

  ProductDto({
    this.id,
    required this.name,
    required this.price,
    this.category,
    this.subcategory,
    this.quantity,
    this.receiptId,
  });

  factory ProductDto.fromJson(Map<String, dynamic> json) => ProductDto(
    id: json['id'],
    name: json['name'] ?? '',
    price: (json['price'] as num?)?.toDouble() ?? 0.0,
    category: json['category'],
    subcategory: json['subcategory'],
    quantity:
        (json['quantity'] as num?)?.toInt() ??
        int.tryParse('${json['quantity']}'),
    receiptId: json['receiptId'],
  );
}

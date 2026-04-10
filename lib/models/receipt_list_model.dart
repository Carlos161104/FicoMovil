class ReceiptListItem {
  final int? id;
  final String name;
  final String date;
  final double total;
  final String paymentMethod;
  final String s3Key;
  final List<ReceiptProductItem> products;

  ReceiptListItem({
    this.id,
    required this.name,
    required this.date,
    required this.total,
    required this.paymentMethod,
    required this.s3Key,
    required this.products,
  });

  factory ReceiptListItem.fromJson(Map<String, dynamic> json) =>
      ReceiptListItem(
        id: json['id'],
        name: json['name'] ?? '',
        date: json['date'] ?? '',
        total: (json['total'] ?? 0).toDouble(),
        paymentMethod: json['paymentMethod'] ?? '',
        s3Key: json['s3Key'] ?? '',
        products:
            (json['products'] as List<dynamic>?)
                ?.map((e) => ReceiptProductItem.fromJson(e))
                .toList() ??
            [],
      );

  /// Categoría principal: la del primer producto, o vacío si no hay productos.
  String get primaryCategory =>
      products.isNotEmpty ? products.first.category : '';

  /// Subcategoría principal: la del primer producto.
  String get primarySubcategory =>
      products.isNotEmpty ? products.first.subcategory : '';
}

class ReceiptProductItem {
  final int? id;
  final String name;
  final double price;
  final String category;
  final String subcategory;
  final String quantity;

  ReceiptProductItem({
    this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.subcategory,
    required this.quantity,
  });

  factory ReceiptProductItem.fromJson(Map<String, dynamic> json) =>
      ReceiptProductItem(
        id: json['id'],
        name: json['name'] ?? '',
        price: (json['price'] ?? 0).toDouble(),
        category: json['category'] ?? '',
        subcategory: json['subcategory'] ?? '',
        quantity: json['quantity']?.toString() ?? '1',
      );
}

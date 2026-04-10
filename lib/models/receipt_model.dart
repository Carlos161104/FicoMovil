class ProductRequest {
  String name;
  double price;
  String category;
  String subcategory;
  String quantity;

  ProductRequest({
    this.name = '',
    this.price = 0.0,
    this.category = '',
    this.subcategory = '',
    this.quantity = '1',
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "price": price,
    "category": category,
    "subcategory": subcategory,
    "quantity": quantity,
  };
}

class ReceiptRequest {
  final String name;
  final String date;
  final double total;
  final String paymentMethod;
  final String s3Key;
  final List<ProductRequest> products;

  ReceiptRequest({
    required this.name,
    required this.date,
    required this.total,
    required this.paymentMethod,
    this.s3Key = '',
    required this.products,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "date": date,
    "total": total,
    "paymentMethod": paymentMethod,
    "s3Key": s3Key,
    "products": products.map((p) => p.toJson()).toList(),
  };
}

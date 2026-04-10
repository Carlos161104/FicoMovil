import 'package:fico_uno/models/receipt_list_model.dart';

class CategoryDto {
  final String name;
  final double total;

  CategoryDto({required this.name, required this.total});

  factory CategoryDto.fromJson(Map<String, dynamic> json) => CategoryDto(
    name: json['name'] ?? '',
    total: (json['total'] ?? 0).toDouble(),
  );
}

class ReceiptDto {
  final int? id;
  final String? name;
  final String? date;
  final double? total;
  final String? paymentMethod;
  final String? s3Key;
  final List<ReceiptProductItem>? products;

  ReceiptDto({
    this.id,
    this.name,
    this.date,
    this.total,
    this.paymentMethod,
    this.s3Key,
    this.products,
  });

  factory ReceiptDto.fromJson(Map<String, dynamic> json) => ReceiptDto(
    id: json['id'],
    name: json['name'],
    date: json['date'],
    total: (json['total'] ?? 0).toDouble(),
    paymentMethod: json['paymentMethod'],
    s3Key: json['s3Key'],
    products: json['products'],
  );
}

class DashboardData {
  final String name;
  final String email;
  final double budget;
  final double totalOfMonth;
  final double average;
  final double total;
  final List<ReceiptDto> receiptsDto;
  final List<CategoryDto> categoriesDto;

  DashboardData({
    required this.name,
    required this.email,
    required this.budget,
    required this.totalOfMonth,
    required this.average,
    required this.total,
    required this.receiptsDto,
    required this.categoriesDto,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    budget: (json['budget'] ?? 0).toDouble(),
    totalOfMonth: (json['totalOfMonth'] ?? 0).toDouble(),
    average: (json['average'] ?? 0).toDouble(),
    total: (json['total'] ?? 0).toDouble(),
    receiptsDto:
        (json['receiptsDto'] as List<dynamic>?)
            ?.map((e) => ReceiptDto.fromJson(e))
            .toList() ??
        [],
    categoriesDto:
        (json['categoriesDto'] as List<dynamic>?)
            ?.map((e) => CategoryDto.fromJson(e))
            .toList() ??
        [],
  );
}

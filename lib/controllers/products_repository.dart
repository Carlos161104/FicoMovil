import 'dart:convert';
import 'package:fico_uno/constants/api_constants.dart';
import 'package:fico_uno/models/products_model.dart';
import 'package:fico_uno/models/receipt_list_model.dart';
import 'package:http/http.dart' as http;

class ProductsRepository {
  final http.Client client;
  ProductsRepository(this.client);

  Future<List<ProductDto>> getProducts(int? id) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.savedDataEndpoint(id)}',
    );

    final response = await client.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final allreceipData = ReceiptListItem.fromJson(json);
      return allreceipData.products
          .map(
            (product) => ProductDto(
              id: product.id,
              name: product.name,
              price: product.price,
              category: product.category,
              subcategory: product.subcategory,
              quantity: int.tryParse(product.quantity),
              receiptId: allreceipData.id,
            ),
          )
          .toList();
    }

    return [];
  }

  Future<ReceiptListItem?> getReceiptDetails(int? id) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.savedDataEndpoint(id)}',
    );

    final response = await client.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return ReceiptListItem.fromJson(json);
    }

    return null;
  }

  Future<bool> deleteReceipt(int receiptId) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.deleteReceiptEndpoint(receiptId)}',
    );

    final response = await client.delete(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    return response.statusCode == 200 || response.statusCode == 204;
  }
}

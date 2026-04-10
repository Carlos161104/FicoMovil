import 'dart:convert';
import 'package:fico_uno/constants/api_constants.dart';
import 'package:fico_uno/models/receipt_model.dart';
import 'package:http/http.dart' as http;

class ReceiptRepository {
  final http.Client client;
  ReceiptRepository(this.client);

  Future<bool> addReceipt(int userId, ReceiptRequest data) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.addReceiptEndpoint(userId)}',
    );

    final response = await client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data.toJson()),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }
}

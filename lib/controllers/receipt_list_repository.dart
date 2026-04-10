import 'dart:convert';
import 'package:fico_uno/constants/api_constants.dart';
import 'package:fico_uno/models/dashboard_model.dart';
import 'package:fico_uno/models/receipt_list_model.dart';
import 'package:http/http.dart' as http;

class ReceiptListRepository {
  final http.Client client;
  ReceiptListRepository(this.client);

  Future<List<ReceiptListItem>?> getSavedData(int userId) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.dashboardEndpoint}$userId',
    );

    final response = await client.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final dashboardData = DashboardData.fromJson(json);
      return dashboardData.receiptsDto
          .map(
            (receipt) => ReceiptListItem(
              id: receipt.id,
              name: receipt.name ?? '',
              total: receipt.total ?? 0,
              date: receipt.date ?? '',
              paymentMethod: receipt.paymentMethod ?? '',
              s3Key: receipt.s3Key ?? '',
              products: receipt.products ?? [],
            ),
          )
          .toList();
    }

    return null;
  }
}

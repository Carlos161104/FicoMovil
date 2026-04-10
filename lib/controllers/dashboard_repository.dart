import 'dart:convert';
import 'package:fico_uno/constants/api_constants.dart';
import 'package:fico_uno/models/dashboard_model.dart';
import 'package:http/http.dart' as http;

class DashboardRepository {
  final http.Client client;
  DashboardRepository(this.client);

  Future<DashboardData?> getDashboard(int id) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.dashboardEndpoint}$id',
    );

    final response = await client.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return DashboardData.fromJson(json);
    }

    return null;
  }
}

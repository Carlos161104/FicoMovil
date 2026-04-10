import 'dart:convert';
import 'package:fico_uno/constants/api_constants.dart';
import 'package:fico_uno/models/account_model.dart';
import 'package:http/http.dart' as http;

class AccountRepository {
  final http.Client client;
  AccountRepository(this.client);

  Future<bool> updateAccount(int id, AccountUpdate data) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.editAccountEndpoint(id)}',
    );

    final response = await client.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data.toJson()),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<http.Response> loginAccount(String email, String password) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}',
    );

    final response = await client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return response;
  }

  Future<bool> registerAccount(RegisterRequest data) async {
    final url = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.createUserEndpoint}',
    );

    final response = await client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    }

    return false;
  }
}

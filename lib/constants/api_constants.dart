class ApiConstants {
  static const String baseUrl = 'http://10.0.2.2:8080/api/';
  static const String dashboardEndpoint = 'dashboard/';
  static const String createUserEndpoint = 'createUser';

  static String editAccountEndpoint(int id) => 'editAccount/$id';
  static const String loginEndpoint = 'login';
  static String addReceiptEndpoint(int userId) => '$userId/addReceipt';
  static String savedDataEndpoint(int? userId) =>
      'editReceipt/$userId/savedData';
  static String deleteReceiptEndpoint(int receiptId) =>
      'dashboard/$receiptId/deleteReceipt';
}

class AccountUpdate {
  final String password;
  final String s3_key;

  AccountUpdate({required this.password, this.s3_key = "pepe"});

  Map<String, dynamic> toJson() => {"password": password, "s3_key": s3_key};
}

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {"email": email, "password": password};
}

class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final String s3_key;

  RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    this.s3_key = "",
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "email": email,
    "password": password,
    "s3_key": s3_key,
  };
}

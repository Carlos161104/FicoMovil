import 'dart:convert';

import 'package:fico_uno/controllers/account_repository.dart';
import 'package:fico_uno/widgets/dashboard/main_dashboard.dart';
import 'package:fico_uno/widgets/register/non_pass.dart';
import 'package:fico_uno/widgets/register/register.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  // VARIABLES
  String email = "";
  String password = "";
  bool rememberMe = false;

  // CONTROLLERS
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                spreadRadius: 10,
                blurRadius: 10,
                offset: const Offset(10, 10),
              ),
            ],
          ),

          child: Padding(
            padding: const EdgeInsets.all(20.0),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                logo(),

                const Text(
                  'Bienvenido',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123E6B),
                  ),
                ),

                const Text(
                  'Ingrese los datos que se solicitan',
                  style: TextStyle(fontSize: 15, color: Color(0xFF6E8BA6)),
                ),

                Formulario(
                  emailController: emailController,
                  passwordController: passwordController,

                  onEmailChanged: (value) {
                    email = value;
                  },

                  onPasswordChanged: (value) {
                    password = value;
                  },
                ),

                rememberme(context),

                ElevatedButton(
                  onPressed: () async {
                    debugPrint("Email: $email");
                    debugPrint("Password: $password");
                    debugPrint("RememberMe: $rememberMe");

                    final repository = AccountRepository(http.Client());
                    final success = await repository.loginAccount(
                      email,
                      password,
                    );
                    if (success.statusCode == 200) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => MainDashboard(
                                id: int.parse(
                                  jsonDecode(success.body)['id'].toString(),
                                ),
                              ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Error al iniciar sesión. Verifique sus credenciales.',
                          ),
                        ),
                      );
                    }
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B8FAF), // Color teal
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    minimumSize: const Size(double.infinity, 50),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),

                  child: const Text(
                    'Ingresar',
                    style: TextStyle(color: Colors.white),
                  ),
                ),

                register(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Row rememberme(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Checkbox(
              value: rememberMe,
              onChanged: (value) {
                setState(() {
                  rememberMe = value!;
                });
              },
            ),

            const Text('Recordarme'),
          ],
        ),

        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NonPass()),
            );
          },

          child: const Text(
            '¿Olvido su contraseña?',
            style: TextStyle(color: Color(0xFF123E6B), fontFamily: 'Roboto'),
          ),
        ),
      ],
    );
  }

  Row register(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('¿No tiene una cuenta?'),

        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Register()),
            );
          },

          child: const Text('Cree una cuenta'),
        ),
      ],
    );
  }

  Column logo() {
    return Column(
      children: [
        Image.asset('assets/images/ficologo.webp', width: 150, height: 150),

        RichText(
          text: TextSpan(
            text: 'F',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B8FAF),
            ),
            children: [
              TextSpan(text: 'iCo', style: TextStyle(color: Color(0xFF123E6B))),
            ],
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}

class Formulario extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;

  final Function(String) onEmailChanged;
  final Function(String) onPasswordChanged;

  const Formulario({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.onEmailChanged,
    required this.onPasswordChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Correo electrónico',
          style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'Correo electrónico',
            border: OutlineInputBorder(),
          ),
          onChanged: onEmailChanged,
        ),

        const SizedBox(height: 20),
        const Text(
          'Contraseña',
          style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Contraseña',
            border: OutlineInputBorder(),
          ),
          onChanged: onPasswordChanged,
        ),
      ],
    );
  }
}

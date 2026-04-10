import 'package:fico_uno/controllers/account_repository.dart';
import 'package:fico_uno/models/account_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RecuperacionPass2 extends StatefulWidget {
  final String gmail;

  const RecuperacionPass2({super.key, required this.gmail});

  @override
  State<RecuperacionPass2> createState() => _RecuperacionPass2State();
}

class _RecuperacionPass2State extends State<RecuperacionPass2> {
  String password = "";
  String confirmPassword = "";
  late String gmail;

  @override
  void initState() {
    super.initState();
    gmail = widget.gmail;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: Container()),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 600,
            width: 327,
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
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    'Ingresa tu nueva contraaseña',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontFamily: 'Roboto',
                      color: Color(0xFF123E6B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'La contraseña debe tener al menos 8 caracteres, incluir una mayúscula, un número y un símbolo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'Roboto',
                      color: Color(0xFF6E8BA6),
                    ),
                  ),
                  form(),
                  ElevatedButton(
                    onPressed: () async {
                      if (password != confirmPassword ||
                          password.isEmpty ||
                          confirmPassword.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Las contraseñas no coinciden'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      } else {
                        final data = AccountUpdate(password: password);

                        final repository = AccountRepository(http.Client());
                        bool success = await repository.updateAccount(4, data);

                        if (success) {
                          // Enviar al login
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Contraseña actualizada exitosamente. Por favor, inicia sesión con tu nueva contraseña.',
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Error al actualizar la contraseña. Por favor, inténtalo de nuevo.',
                              ),
                            ),
                          );
                        }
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
                      'Confirmar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: Container()),
        ],
      ),
    );
  }

  Column form() {
    return Column(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nueva contraseña',
              style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
            ),
            SizedBox(height: 10),
            TextField(
              onChanged: (value) {
                setState(() {
                  password = value;
                });
              },
              obscureText: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Ingresa tu nueva contraseña',
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Confirmar contraseña',
              style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
            ),
            SizedBox(height: 10),
            TextField(
              onChanged: (value) {
                setState(() {
                  confirmPassword = value;
                });
              },
              obscureText: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Confirma tu nueva contraseña',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

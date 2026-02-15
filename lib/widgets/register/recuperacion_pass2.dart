import 'package:flutter/material.dart';

class RecuperacionPass2 extends StatefulWidget {
  const RecuperacionPass2({super.key});

  @override
  State<RecuperacionPass2> createState() => _RecuperacionPass2State();
}

class _RecuperacionPass2State extends State<RecuperacionPass2> {
  String password = "";
  String confirmPassword = "";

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
                    onPressed: () {
                      debugPrint('Nueva contraseña: $password');
                      debugPrint('Confirmar contraseña: $confirmPassword');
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
                      'Siguiente',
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

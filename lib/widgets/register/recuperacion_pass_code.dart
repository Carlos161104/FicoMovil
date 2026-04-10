import 'package:fico_uno/widgets/register/recuperacion_pass2.dart';
import 'package:flutter/material.dart';

class RecuperacionPassCode extends StatefulWidget {
  final String gmail;

  const RecuperacionPassCode({super.key, required this.gmail});

  @override
  State<RecuperacionPassCode> createState() => _RecuperacionPassCodeState();
}

class _RecuperacionPassCodeState extends State<RecuperacionPassCode> {
  // Variable para almacenar el código ingresado
  String codigoRecuperacion = "";

  // Controlador del input (opcional pero recomendado)
  final TextEditingController codigoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: Container()),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 500,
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
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Codigo de recuperación',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                      color: Color(0xFF123E6B),
                    ),
                  ),
                  const Text(
                    'Ingrese en el siguiente apartado el codigo que le llego a su correo electronico ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15,
                      color: Color(0xFF6E8BA6),
                    ),
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ingresar el codigo',
                        style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: codigoController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: "Código de recuperación",
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            codigoRecuperacion = value;
                          });
                        },
                      ),
                    ],
                  ),

                  ElevatedButton(
                    onPressed: () {
                      debugPrint('$codigoController');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  RecuperacionPass2(gmail: widget.gmail),
                        ),
                      );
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
                        fontSize: 18,
                        fontFamily: 'Roboto',
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text('¿No recibiste el código?'),
                      ElevatedButton(
                        onPressed: () {
                          debugPrint('$codigoController');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 15,
                          ),
                          minimumSize: const Size(double.infinity, 50),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                          ),
                        ),
                        child: const Text(
                          'Reenviar',
                          style: TextStyle(fontSize: 16, fontFamily: 'Roboto'),
                        ),
                      ),
                    ],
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
}

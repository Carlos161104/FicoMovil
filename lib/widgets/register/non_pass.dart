import 'package:fico_uno/widgets/register/recuperacion_pass_code.dart';
import 'package:flutter/material.dart';

class NonPass extends StatefulWidget {
  const NonPass({super.key});

  @override
  State<NonPass> createState() => _NonPassState();
}

class _NonPassState extends State<NonPass> {
  // Variable para almacenar el correo
  String correoElectronico = "";

  // Controller para el TextField
  final TextEditingController correoController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: Container()),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 442,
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
                children: [
                  const Text(
                    'Recuperacion de contraseña',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                      color: Color(0xFF123E6B),
                    ),
                  ),
                  const Text(
                    'Ingrese su corre electrónico y se le envierá un link de recuperación.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 15,
                      color: Color(0xFF6E8BA6),
                    ),
                  ),

                  // Formulario con controller y callback
                  FormCorreo(
                    controller: correoController,
                    onChanged: (value) {
                      setState(() {
                        correoElectronico = value;
                      });
                    },
                  ),

                  ElevatedButton(
                    onPressed: () {
                      if (correoElectronico.isEmpty) {
                        // Mostrar un mensaje de error si el correo está vacío
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Por favor, ingrese su correo electrónico.',
                            ),
                          ),
                        );
                        return;
                      } else {
                        debugPrint("Correo ingresado: $correoElectronico");
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => RecuperacionPassCode(
                                  gmail: correoElectronico,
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
                      'Enviar codigo de recuperación',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_back,
                          size: 13,
                          color: Color.fromARGB(137, 0, 0, 0),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Regresar a login',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 13,
                            color: Color.fromARGB(137, 0, 0, 0),
                          ),
                        ),
                      ],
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
}

class FormCorreo extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;

  const FormCorreo({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Correo electronico',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 15,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'Ingrese su correo electrónico',
            border: OutlineInputBorder(),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

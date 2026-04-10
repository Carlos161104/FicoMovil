import 'package:fico_uno/controllers/account_repository.dart';
import 'package:fico_uno/models/account_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  // VARIABLES
  String nombre = "";
  String apellido = "";
  String email = "";
  String empresa = "";
  String password = "";
  String confirmPassword = "";
  bool aceptaTerminos = false;

  // CONTROLLERS
  final nombreController = TextEditingController();
  final apellidoController = TextEditingController();
  final emailController = TextEditingController();
  final empresaController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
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
                  'Crear cuenta',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123E6B),
                  ),
                ),

                const Text(
                  'Únete a FiCo y comienza a gestionar tus gastos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Color(0xFF6E8BA6)),
                ),

                Formulario(
                  nombreController: nombreController,
                  apellidoController: apellidoController,
                  emailController: emailController,
                  empresaController: empresaController,
                  passwordController: passwordController,
                  confirmPasswordController: confirmPasswordController,

                  onNombreChanged: (value) => nombre = value,
                  onApellidoChanged: (value) => apellido = value,
                  onEmailChanged: (value) => email = value,
                  onEmpresaChanged: (value) => empresa = value,
                  onPasswordChanged: (value) => password = value,
                  onConfirmPasswordChanged: (value) => confirmPassword = value,
                ),

                Row(
                  children: [
                    Checkbox(
                      value: aceptaTerminos,
                      onChanged: (value) {
                        setState(() {
                          aceptaTerminos = value!;
                        });
                      },
                    ),
                    const Text('Acepto los terminos y condiciones'),
                  ],
                ),

                ElevatedButton(
                  onPressed: () async {
                    // Validaciones básicas
                    if (nombre.isEmpty || email.isEmpty || password.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Por favor complete todos los campos.'),
                        ),
                      );
                      return;
                    }

                    if (password != confirmPassword) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Las contraseñas no coinciden.'),
                        ),
                      );
                      return;
                    }

                    if (!aceptaTerminos) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Debe aceptar los términos y condiciones.',
                          ),
                        ),
                      );
                      return;
                    }

                    // Combinar nombre y apellido en el campo "name"
                    final fullName = '$nombre $apellido'.trim();

                    final data = RegisterRequest(
                      name: fullName,
                      email: email,
                      password: password,
                    );

                    final repository = AccountRepository(http.Client());
                    final success = await repository.registerAccount(data);

                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('¡Cuenta creada exitosamente!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                      Navigator.pop(context); // Regresa al login
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Error al crear la cuenta. Intente de nuevo.',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B8FAF),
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
                    'Crear cuenta',
                    style: TextStyle(color: Colors.white),
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿Ya tienes una cuenta?'),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Ingresar',
                        style: TextStyle(
                          color: Color(0xFF123E6B),
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Formulario extends StatelessWidget {
  final TextEditingController nombreController;
  final TextEditingController apellidoController;
  final TextEditingController emailController;
  final TextEditingController empresaController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;

  final Function(String) onNombreChanged;
  final Function(String) onApellidoChanged;
  final Function(String) onEmailChanged;
  final Function(String) onEmpresaChanged;
  final Function(String) onPasswordChanged;
  final Function(String) onConfirmPasswordChanged;

  const Formulario({
    super.key,
    required this.nombreController,
    required this.apellidoController,
    required this.emailController,
    required this.empresaController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.onNombreChanged,
    required this.onApellidoChanged,
    required this.onEmailChanged,
    required this.onEmpresaChanged,
    required this.onPasswordChanged,
    required this.onConfirmPasswordChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nombre',
                    style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: nombreController,
                    decoration: const InputDecoration(
                      hintText: 'Nombre',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: onNombreChanged,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Apellido',
                    style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: apellidoController,
                    decoration: const InputDecoration(
                      hintText: 'Apellido',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: onApellidoChanged,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),
        const Text(
          'Email',
          style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: emailController,
          decoration: const InputDecoration(
            hintText: 'Email',
            border: OutlineInputBorder(),
          ),
          onChanged: onEmailChanged,
        ),

        const SizedBox(height: 15),
        const Text(
          'Empresa',
          style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: empresaController,
          decoration: const InputDecoration(
            hintText: 'Empresa',
            border: OutlineInputBorder(),
          ),
          onChanged: onEmpresaChanged,
        ),

        const SizedBox(height: 15),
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

        const SizedBox(height: 15),
        const Text(
          'Confirmar contraseña',
          style: TextStyle(fontFamily: 'Roboto', fontSize: 15),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: confirmPasswordController,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Confirmar contraseña',
            border: OutlineInputBorder(),
          ),
          onChanged: onConfirmPasswordChanged,
        ),
      ],
    );
  }
}

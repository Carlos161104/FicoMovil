import 'package:flutter/material.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  String user = 'Pepe';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/ficologo.webp', width: 50, height: 50),
            Expanded(
              child: Text(
                'Bienvenido $user',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.settings),
                  onPressed: () {
                    // Acción para abrir la configuración
                  },
                ),
                IconButton(
                  icon: Icon(Icons.supervised_user_circle),
                  onPressed: () {
                    // Acción para cerrar sesión
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      body: Text(
        'Bienvenido al Dashboard',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}

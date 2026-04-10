import 'package:flutter/material.dart';

class AccionesCard extends StatelessWidget {
  final VoidCallback onVerRecibos;
  final VoidCallback onGenerarReporte;
  final VoidCallback onEntradaManual;
  final VoidCallback onEscanearTicket;

  const AccionesCard({
    super.key,
    required this.onVerRecibos,
    required this.onGenerarReporte,
    required this.onEntradaManual,
    required this.onEscanearTicket,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.12),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Acciones',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123E6B),
            ),
          ),

          const SizedBox(height: 12),

          // Acción: Ver todos los recibos
          _accionItem(
            icon: Icons.receipt_long,
            label: 'Ver todos los recibos',
            onTap: onVerRecibos,
            filled: false,
          ),

          const SizedBox(height: 10),

          // Acción: Generar reporte
          _accionItem(
            icon: Icons.bar_chart,
            label: 'Generar reporte',
            onTap: onGenerarReporte,
            filled: false,
          ),

          const SizedBox(height: 10),

          // Acción: Entrada manual (verde)
          _accionItem(
            icon: Icons.add,
            label: 'Entrada manual',
            onTap: onEntradaManual,
            filled: true,
            fillColor: const Color(0xFF4CAF50),
          ),

          const SizedBox(height: 10),

          // Acción: Escanear ticket (azul oscuro)
          _accionItem(
            icon: Icons.camera_alt,
            label: 'Escanear ticket',
            onTap: onEscanearTicket,
            filled: true,
            fillColor: const Color(0xFF123E6B),
          ),
        ],
      ),
    );
  }

  Widget _accionItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool filled,
    Color fillColor = Colors.transparent,
  }) {
    final Color textColor = filled ? Colors.white : const Color(0xFF123E6B);
    final Color iconColor = filled ? Colors.white : const Color(0xFF6E8BA6);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: filled ? fillColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border:
              filled
                  ? null
                  : Border.all(color: const Color(0xFFDDE3EA), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

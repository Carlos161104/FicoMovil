import 'package:flutter/material.dart';
import 'package:fico_uno/models/dashboard_model.dart';

class TotalGastosCard extends StatelessWidget {
  final DashboardData data;

  const TotalGastosCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Calcular variación vs mes pasado (usando average como referencia)
    final double variacion =
        data.average > 0
            ? ((data.totalOfMonth - data.average) / data.average) * 100
            : 0;
    final bool isPositive = variacion >= 0;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total de gastos',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF123E6B),
                ),
              ),
              const Icon(
                Icons.attach_money,
                color: Color(0xFF6E8BA6),
                size: 22,
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            '\$${data.totalOfMonth.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123E6B),
            ),
          ),

          const SizedBox(height: 6),

          Row(
            children: [
              Icon(
                isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                size: 14,
                color: isPositive ? Colors.red : Colors.green,
              ),
              const SizedBox(width: 4),
              Text(
                '${variacion.abs().toStringAsFixed(1)}% desde el mes pasado',
                style: TextStyle(
                  fontSize: 13,
                  color: isPositive ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

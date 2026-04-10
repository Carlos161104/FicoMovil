import 'package:fico_uno/controllers/products_repository.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fico_uno/models/receipt_list_model.dart';

class ReceiptDetails extends StatefulWidget {
  final ReceiptListItem receipt;

  const ReceiptDetails({super.key, required this.receipt});

  @override
  State<ReceiptDetails> createState() => _ReceiptDetailsState();
}

class _ReceiptDetailsState extends State<ReceiptDetails> {
  ReceiptListItem? _receipt;
  bool _isLoading = false;
  bool _isDeleting = false;

  ReceiptListItem get receipt => _receipt ?? widget.receipt;

  @override
  void initState() {
    super.initState();
    if (widget.receipt.products.isEmpty) {
      _fetchReceiptDetails();
    }
  }

  Future<void> _fetchReceiptDetails() async {
    setState(() => _isLoading = true);

    final repository = ProductsRepository(http.Client());
    final details = await repository.getReceiptDetails(widget.receipt.id);

    if (details != null && mounted) {
      setState(() => _receipt = details);
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _deleteReceipt() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Eliminar recibo'),
            content: const Text(
              '¿Estás seguro de que deseas eliminar este recibo? Esta acción no se puede deshacer.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Eliminar'),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    setState(() => _isDeleting = true);

    final repository = ProductsRepository(http.Client());
    final success = await repository.deleteReceipt(receipt.id!);

    if (!mounted) return;

    setState(() => _isDeleting = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al eliminar el recibo. Intenta de nuevo.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: TextButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 15,
            color: Color(0xFF123E6B),
          ),
          label: const Text(
            'Recibos',
            style: TextStyle(color: Color(0xFF123E6B), fontSize: 13),
          ),
        ),
        leadingWidth: 115,
        title: const Text(
          'Detalles',
          style: TextStyle(
            color: Color(0xFF123E6B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildInitialData(),
            _buildProductsSection(),
            _buildDeleteButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialData() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Información',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF123E6B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getTimeDifference(receipt.date),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Fecha'),
                  Text(
                    receipt.date,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  const Text('Método de pago'),
                  Row(
                    children: [
                      Icon(
                        receipt.paymentMethod.toLowerCase() == 'efectivo'
                            ? Icons.money
                            : Icons.credit_card,
                        size: 16,
                        color: const Color(0xFF123E6B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        receipt.paymentMethod,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Monto total'),
                  Text(
                    '\$${receipt.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(width: 40),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductsSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Productos',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(height: 10),
          _isLoading
              ? const Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              )
              : _buildProductsTable(),
        ],
      ),
    );
  }

  Widget _buildProductsTable() {
    if (receipt.products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No hay productos en este recibo'),
        ),
      );
    }

    double grandTotal = 0;
    for (final product in receipt.products) {
      final quantity = int.tryParse(product.quantity) ?? 0;
      grandTotal += product.price * quantity;
    }

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            columns: const [
              DataColumn(label: Text('Nombre')),
              DataColumn(label: Text('Cantidad'), numeric: true),
              DataColumn(label: Text('Categoría')),
              DataColumn(label: Text('Precio Unit.'), numeric: true),
              DataColumn(label: Text('Total'), numeric: true),
            ],
            rows:
                receipt.products.map((product) {
                  final quantity = int.tryParse(product.quantity) ?? 0;
                  final total = product.price * quantity;
                  return DataRow(
                    cells: [
                      DataCell(Text(product.name)),
                      DataCell(Text(quantity.toString())),
                      DataCell(Text(product.category)),
                      DataCell(Text('\$${product.price.toStringAsFixed(2)}')),
                      DataCell(Text('\$${total.toStringAsFixed(2)}')),
                    ],
                  );
                }).toList(),
          ),
        ),
        const Divider(thickness: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Text(
                '\$${grandTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeleteButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _isDeleting ? null : _deleteReceipt,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon:
              _isDeleting
                  ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : const Icon(Icons.delete_outline),
          label: Text(_isDeleting ? 'Eliminando...' : 'Eliminar'),
        ),
      ),
    );
  }

  String _getTimeDifference(String dateStr) {
    final now = DateTime.now();
    final d = DateTime.tryParse(dateStr);
    if (d == null) return dateStr;
    final difference = now.difference(d);

    if (difference.inDays > 365) {
      return 'Hace ${(difference.inDays / 365).floor()} años';
    } else if (difference.inDays > 30) {
      return 'Hace ${(difference.inDays / 30).floor()} meses';
    } else if (difference.inDays > 7) {
      return 'Hace ${(difference.inDays / 7).floor()} semanas';
    } else if (difference.inDays > 0) {
      return 'Hace ${difference.inDays} días';
    } else {
      return 'Hoy';
    }
  }
}

import 'package:fico_uno/controllers/receipt_repository.dart';
import 'package:fico_uno/models/receipt_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class ManualEntry extends StatefulWidget {
  final int id;

  const ManualEntry({super.key, this.id = 0});

  @override
  State<ManualEntry> createState() => _ManualEntryState();
}

class _ManualEntryState extends State<ManualEntry> {
  // ── Información básica ────────────────────────────────────────────────────
  final _nombreController = TextEditingController();
  final _fechaController = TextEditingController();
  String? _metodoPago;
  bool _guardando = false;

  // ── Lista de productos ────────────────────────────────────────────────────
  final List<_ProductoForm> _productos = [_ProductoForm()];

  // ── Catálogos ─────────────────────────────────────────────────────────────
  static const List<String> _metodosPago = [
    'Efectivo',
    'Tarjeta de crédito',
    'Tarjeta de débito',
    'Transferencia',
    'Otro',
  ];

  static const List<String> _categorias = [
    'alimentos',
    'salud',
    'transporte',
    'entretenimiento',
    'servicios',
    'otros',
  ];

  // ── Total reactivo ────────────────────────────────────────────────────────
  double get _total => _productos.fold(0.0, (sum, p) {
    final precio = double.tryParse(p.precioController.text) ?? 0.0;
    final cantidad = int.tryParse(p.cantidadController.text) ?? 1;
    return sum + (precio * cantidad);
  });

  // ── Guardar ───────────────────────────────────────────────────────────────
  Future<void> _guardar() async {
    if (_nombreController.text.trim().isEmpty) {
      _snack('Ingrese el nombre del establecimiento.', isError: true);
      return;
    }
    if (_fechaController.text.trim().isEmpty) {
      _snack('Seleccione una fecha.', isError: true);
      return;
    }
    for (int i = 0; i < _productos.length; i++) {
      if (_productos[i].nombreController.text.trim().isEmpty) {
        _snack('El producto ${i + 1} no tiene nombre.', isError: true);
        return;
      }
    }

    setState(() => _guardando = true);

    final productos =
        _productos.map((p) {
          return ProductRequest(
            name: p.nombreController.text.trim(),
            price: double.tryParse(p.precioController.text) ?? 0.0,
            category: p.categoria ?? '',
            subcategory: p.subcategoriaController.text.trim(),
            quantity:
                p.cantidadController.text.trim().isEmpty
                    ? '1'
                    : p.cantidadController.text.trim(),
          );
        }).toList();

    final receipt = ReceiptRequest(
      name: _nombreController.text.trim(),
      date: _fechaController.text.trim(),
      total: _total,
      paymentMethod: _metodoPago ?? '',
      products: productos,
    );

    final repo = ReceiptRepository(http.Client());
    final success = await repo.addReceipt(widget.id, receipt);

    setState(() => _guardando = false);

    if (success) {
      _snack('¡Gasto registrado exitosamente!', isError: false);
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) Navigator.pop(context, true);
    } else {
      _snack('Error al guardar. Intente de nuevo.', isError: true);
    }
  }

  void _snack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : const Color(0xFF4CAF50),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _fechaController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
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
          'Dashboard',
          style: TextStyle(color: Color(0xFF123E6B), fontSize: 13),
        ),
      ),
      leadingWidth: 115,
      title: const Text(
        'Entrada Manual',
        style: TextStyle(
          color: Color(0xFF123E6B),
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card principal ───────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Añadir gasto manualmente',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF123E6B),
                  ),
                ),
                const SizedBox(height: 20),

                // Nombre del establecimiento
                _label('Nombre del establecimiento *'),
                const SizedBox(height: 6),
                _textField(
                  controller: _nombreController,
                  hint: 'Ej. H-E-B, Walmart...',
                ),
                const SizedBox(height: 20),

                // ── Sección Información Básica ───────────────────────
                const Text(
                  'Informacion Basica',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123E6B),
                  ),
                ),
                const SizedBox(height: 12),

                _label('Fecha *'),
                const SizedBox(height: 6),
                _textField(
                  controller: _fechaController,
                  hint: 'dd/mm/aaaa',
                  prefixIcon: Icons.calendar_today_outlined,
                  readOnly: true,
                  onTap: _pickDate,
                ),
                const SizedBox(height: 14),

                _label('Metodo de pago (Opcional)'),
                const SizedBox(height: 6),
                _dropdown(
                  value: _metodoPago,
                  hint: 'Selecciona el metodo de pago',
                  items: _metodosPago,
                  onChanged: (v) => setState(() => _metodoPago = v),
                ),
                const SizedBox(height: 20),

                // ── Sección Productos ────────────────────────────────
                const Text(
                  'Productos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123E6B),
                  ),
                ),
                const SizedBox(height: 12),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _productos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, index) => _productoItem(index),
                ),

                const SizedBox(height: 12),

                // Botón agregar producto
                _boton(
                  label: '+ Agregar producto',
                  color: const Color(0xFF4CAF50),
                  icon: null,
                  onTap: () => setState(() => _productos.add(_ProductoForm())),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Card Cálculo Total ────────────────────────────────────────
          _card(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Calculo Total:',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF123E6B),
                  ),
                ),
                Text(
                  '\$${_total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123E6B),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Botón Guardar ─────────────────────────────────────────────
          GestureDetector(
            onTap: _guardando ? null : _guardar,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF123E6B),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  _guardando
                      ? const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                      : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.save_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Guardar',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // ── Widget de un producto ─────────────────────────────────────────────────
  Widget _productoItem(int index) {
    final p = _productos[index];
    final canDelete = _productos.length > 1;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFDDE3EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fila: Nombre | Precio | Cantidad
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Nombre del producto'),
                    const SizedBox(height: 4),
                    _textField(
                      controller: p.nombreController,
                      hint: 'Nombre',
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Precio'),
                    const SizedBox(height: 4),
                    _textField(
                      controller: p.precioController,
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*'),
                        ),
                      ],
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Cant.'),
                    const SizedBox(height: 4),
                    _textField(
                      controller: p.cantidadController,
                      hint: '1',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Fila: Categoría | Subcategoría
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Categoria'),
                    const SizedBox(height: 4),
                    _dropdown(
                      value: p.categoria,
                      hint: 'Categoria',
                      items: _categorias,
                      onChanged: (v) => setState(() => p.categoria = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Subcategoria'),
                    const SizedBox(height: 4),
                    _textField(
                      controller: p.subcategoriaController,
                      hint: 'Subcategoria',
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Botón eliminar
          GestureDetector(
            onTap:
                canDelete
                    ? () => setState(() => _productos.removeAt(index))
                    : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: canDelete ? Colors.red : Colors.red.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, color: Colors.white, size: 17),
                  SizedBox(width: 6),
                  Text(
                    'Eliminar',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers UI ────────────────────────────────────────────────────────────
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.10),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: Color(0xFF6E8BA6),
    ),
  );

  Widget _boton({
    required String label,
    required Color color,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 17),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    IconData? prefixIcon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool readOnly = false,
    VoidCallback? onTap,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 13, color: Color(0xFF123E6B)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFB0BEC5)),
        prefixIcon:
            prefixIcon != null
                ? Icon(prefixIcon, size: 17, color: const Color(0xFF6E8BA6))
                : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1B8FAF), width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _dropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      hint: Text(
        hint,
        style: const TextStyle(fontSize: 13, color: Color(0xFFB0BEC5)),
      ),
      style: const TextStyle(fontSize: 13, color: Color(0xFF123E6B)),
      isExpanded: true,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1B8FAF), width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }
}

// ── Estado interno de cada producto ──────────────────────────────────────────
class _ProductoForm {
  final nombreController = TextEditingController();
  final precioController = TextEditingController();
  final cantidadController = TextEditingController(text: '1');
  final subcategoriaController = TextEditingController();
  String? categoria;
}

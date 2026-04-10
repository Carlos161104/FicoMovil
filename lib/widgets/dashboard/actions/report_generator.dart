import 'package:fico_uno/controllers/dashboard_repository.dart';
import 'package:fico_uno/models/dashboard_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ReportGenerator extends StatefulWidget {
  final int userId;

  const ReportGenerator({super.key, required this.userId});

  @override
  State<ReportGenerator> createState() => _ReportGeneratorState();
}

class _ReportGeneratorState extends State<ReportGenerator> {
  // ── Datos ──────────────────────────────────────────────────────────────────
  DashboardData? _data;
  bool _isLoading = true;
  String? _error;

  // ── Selecciones ────────────────────────────────────────────────────────────
  DateTime? _fechaInicial;
  DateTime? _fechaFinal;
  final Set<String> _categoriasSeleccionadas = {'Todas'};
  bool _reporteGenerado = false;

  // Categorías fijas (igual que en recipe_list)
  static const List<String> _categorias = [
    'Todas',
    'Alimentos',
    'Transporte',
    'Entretenimiento',
    'Equipamiento',
    'Servicios',
    'Otros',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final repo = DashboardRepository(http.Client());
    final data = await repo.getDashboard(widget.userId);
    setState(() {
      _isLoading = false;
      if (data != null) {
        _data = data;
      } else {
        _error = 'No se pudo cargar la información.';
      }
    });
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  String _fmtLargo(DateTime d) {
    const meses = [
      '',
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return '${d.day.toString().padLeft(2, '0')} de ${meses[d.month]}, ${d.year}';
  }

  Future<void> _pickFecha({required bool esInicial}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(primary: Color(0xFF123E6B)),
            ),
            child: child!,
          ),
    );
    if (picked != null) {
      setState(() {
        if (esInicial) {
          _fechaInicial = picked;
        } else {
          _fechaFinal = picked;
        }
        _reporteGenerado = false;
      });
    }
  }

  void _toggleCategoria(String cat) {
    setState(() {
      if (cat == 'Todas') {
        _categoriasSeleccionadas
          ..clear()
          ..add('Todas');
      } else {
        _categoriasSeleccionadas.remove('Todas');
        if (_categoriasSeleccionadas.contains(cat)) {
          _categoriasSeleccionadas.remove(cat);
          if (_categoriasSeleccionadas.isEmpty) {
            _categoriasSeleccionadas.add('Todas');
          }
        } else {
          _categoriasSeleccionadas.add(cat);
        }
      }
      _reporteGenerado = false;
    });
  }

  void _generarReporte() {
    if (_fechaInicial == null || _fechaFinal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un rango de fechas para continuar.'),
          backgroundColor: Color(0xFF123E6B),
        ),
      );
      return;
    }
    if (_fechaFinal!.isBefore(_fechaInicial!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La fecha final debe ser posterior a la inicial.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _reporteGenerado = true);
  }

  // ── Datos calculados para el reporte ───────────────────────────────────────
  List<ReceiptDto> get _recibosFiltrados {
    if (_data == null) return [];
    return _data!.receiptsDto.where((r) {
      final d = DateTime.tryParse(r.date ?? '');
      if (d == null) return false;
      final inicio = _fechaInicial!;
      final fin = _fechaFinal!.add(const Duration(days: 1));
      return !d.isBefore(inicio) && d.isBefore(fin);
    }).toList();
  }

  double get _totalGastado =>
      _recibosFiltrados.fold(0, (sum, r) => sum + (r.total ?? 0));

  double get _promedio =>
      _recibosFiltrados.isEmpty ? 0 : _totalGastado / _recibosFiltrados.length;

  List<CategoryDto> get _categoriasFiltradas {
    if (_data == null) return [];
    final cats = _data!.categoriesDto;
    if (_categoriasSeleccionadas.contains('Todas')) return cats;
    return cats
        .where(
          (c) => _categoriasSeleccionadas.any(
            (sel) => sel.toLowerCase() == c.name.toLowerCase(),
          ),
        )
        .toList();
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: _buildAppBar(),
      body:
          _isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF123E6B)),
              )
              : _error != null
              ? _buildError()
              : _buildBody(),
    );
  }

  AppBar _buildAppBar() => AppBar(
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
      'Reportes',
      style: TextStyle(
        color: Color(0xFF123E6B),
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
    ),
    centerTitle: true,
  );

  Widget _buildError() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, color: Colors.red, size: 48),
        const SizedBox(height: 12),
        Text(_error!, style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            setState(() {
              _isLoading = true;
              _error = null;
            });
            _loadData();
          },
          child: const Text('Reintentar'),
        ),
      ],
    ),
  );

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCategoriaCard(),
          const SizedBox(height: 16),
          _buildRangoFechasCard(),
          const SizedBox(height: 16),
          _buildCategoriasCard(),
          const SizedBox(height: 16),
          _buildBotonGenerar(),
          const SizedBox(height: 16),
          _buildVistaPrevia(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── Sección: Categoría del reporte ────────────────────────────────────────
  Widget _buildCategoriaCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle('Categoría'),
          _cardSubtitle('Elige el tipo de reporte a generar'),
          const SizedBox(height: 14),
          // Opción activa: Informe contable básico
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF3F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF123E6B), width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF123E6B),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.receipt_long,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informe contable básico',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF123E6B),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Formato contable simple para la contabilidad',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6E8BA6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Opción próximamente
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFDDE3EA)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE3EA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.receipt_long,
                    color: Color(0xFFB0BEC5),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Próximamente (Deducibles)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB0BEC5),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Disponible en futuras versiones',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFFB0BEC5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Sección: Rango de fechas ───────────────────────────────────────────────
  Widget _buildRangoFechasCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle('Rango de fechas'),
          _cardSubtitle('Selecciona el periodo para tu reporte'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _fechaField(esInicial: true)),
              const SizedBox(width: 10),
              Expanded(child: _fechaField(esInicial: false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fechaField({required bool esInicial}) {
    final fecha = esInicial ? _fechaInicial : _fechaFinal;
    return GestureDetector(
      onTap: () => _pickFecha(esInicial: esInicial),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDDE3EA)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 14,
              color: Color(0xFF6E8BA6),
            ),
            const SizedBox(width: 6),
            Text(
              fecha != null
                  ? _fmt(fecha)
                  : (esInicial ? 'Fecha inicial' : 'Fecha final'),
              style: TextStyle(
                fontSize: 12,
                color:
                    fecha != null
                        ? const Color(0xFF123E6B)
                        : const Color(0xFFB0BEC5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Sección: Filtrar por categorías ───────────────────────────────────────
  Widget _buildCategoriasCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle('Categorías'),
          _cardSubtitle('Filtrar por categorías'),
          const SizedBox(height: 14),
          ..._categorias.map((cat) => _checkboxRow(cat)),
        ],
      ),
    );
  }

  Widget _checkboxRow(String cat) {
    final selected = _categoriasSeleccionadas.contains(cat);
    return GestureDetector(
      onTap: () => _toggleCategoria(cat),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF123E6B) : Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color:
                      selected
                          ? const Color(0xFF123E6B)
                          : const Color(0xFFDDE3EA),
                  width: 1.5,
                ),
              ),
              child:
                  selected
                      ? const Icon(Icons.check, color: Colors.white, size: 12)
                      : null,
            ),
            const SizedBox(width: 10),
            Text(
              cat,
              style: const TextStyle(fontSize: 13, color: Color(0xFF123E6B)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Botón generar ──────────────────────────────────────────────────────────
  Widget _buildBotonGenerar() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _generarReporte,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF123E6B),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        icon: const Icon(Icons.receipt_long, size: 18),
        label: const Text(
          'Generar Reporte',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // ── Vista previa ───────────────────────────────────────────────────────────
  Widget _buildVistaPrevia() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('Vista previa'),
                  if (_reporteGenerado &&
                      _fechaInicial != null &&
                      _fechaFinal != null)
                    Text(
                      'Informe contable básico ',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6E8BA6),
                      ),
                    )
                  else
                    _cardSubtitle('xxxxxxxxxxxxxxxx'),
                ],
              ),
              // Botones PDF y Excel (deshabilitados)
              Row(
                children: [
                  _botonDescarga(label: 'PDF', icon: Icons.download),
                  const SizedBox(width: 8),
                  _botonDescarga(label: 'Excel', icon: Icons.download),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          _reporteGenerado
              ? _buildContenidoReporte()
              : _buildPlaceholderReporte(),
        ],
      ),
    );
  }

  Widget _botonDescarga({required String label, required IconData icon}) {
    return Opacity(
      opacity: 0.35,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7FA),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDDE3EA)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: const Color(0xFF6E8BA6)),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6E8BA6)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderReporte() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              Icon(
                Icons.insert_drive_file_outlined,
                size: 64,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 12),
              const Text(
                'Vista previa',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6E8BA6),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Configure los ajustes de su informe y haga\nclic en «Generar informe» para ver una\nvista previa.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFF6E8BA6)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildContenidoReporte() {
    final recibos = _recibosFiltrados;
    final total = _totalGastado;
    final promedio = _promedio;
    final cats = _categoriasFiltradas;
    final catTotal = cats.fold<double>(0, (s, c) => s + c.total);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título del reporte
        Center(
          child: Column(
            children: [
              const Text(
                'Informe contable básico',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123E6B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Periodo: ${_fmtLargo(_fechaInicial!)} - ${_fmtLargo(_fechaFinal!)}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF6E8BA6)),
                textAlign: TextAlign.center,
              ),
              Text(
                'Generado el ${_fmtLargo(DateTime.now())}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF6E8BA6)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Divider(thickness: 0.5),
        const SizedBox(height: 14),

        // Métricas en grid 2x2
        Row(
          children: [
            Expanded(
              child: _metricaTile(
                '\$${total.toStringAsFixed(2)}',
                'Total Gastado',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: _metricaTile('${recibos.length}', 'Entradas')),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _metricaTile(
                '\$${_data!.budget.toStringAsFixed(2)}',
                'Presupuesto',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricaTile(
                '\$${promedio.toStringAsFixed(2)}',
                'Promedio',
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),
        const Divider(thickness: 0.5),
        const SizedBox(height: 14),

        // Gastos por categoría
        const Text(
          'Gastos por categoría',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF123E6B),
          ),
        ),
        const SizedBox(height: 12),
        if (cats.isEmpty || catTotal == 0)
          const Text(
            'Sin datos para las categorías seleccionadas.',
            style: TextStyle(fontSize: 12, color: Color(0xFF6E8BA6)),
          )
        else
          ...cats.where((c) => c.total > 0).map((c) {
            final pct = catTotal > 0 ? (c.total / catTotal * 100) : 0.0;
            final nombre = c.name[0].toUpperCase() + c.name.substring(1);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        nombre,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF123E6B),
                        ),
                      ),
                      Text(
                        '\$${c.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF123E6B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${pct.toStringAsFixed(0)}% del total',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6E8BA6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: catTotal > 0 ? c.total / catTotal : 0,
                      minHeight: 5,
                      backgroundColor: const Color(0xFFDDE3EA),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF123E6B),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _metricaTile(String valor, String etiqueta) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123E6B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6E8BA6)),
          ),
        ],
      ),
    );
  }

  // ── Helpers de UI ──────────────────────────────────────────────────────────
  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );

  Widget _cardTitle(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.bold,
      color: Color(0xFF123E6B),
    ),
  );

  Widget _cardSubtitle(String text) => Text(
    text,
    style: const TextStyle(fontSize: 12, color: Color(0xFF6E8BA6)),
  );
}

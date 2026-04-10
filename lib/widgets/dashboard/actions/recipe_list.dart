import 'package:fico_uno/controllers/receipt_list_repository.dart';
import 'package:fico_uno/models/receipt_list_model.dart';
import 'package:fico_uno/widgets/dashboard/actions/manual_entry.dart';
import 'package:fico_uno/widgets/dashboard/actions/recipe_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class ReceiptList extends StatefulWidget {
  final int userId;

  const ReceiptList({super.key, required this.userId});

  @override
  State<ReceiptList> createState() => _ReceiptListState();
}

class _ReceiptListState extends State<ReceiptList> {
  // ── Estado ────────────────────────────────────────────────────────────────
  List<ReceiptListItem> _allReceipts = [];
  List<ReceiptListItem> _filtered = [];
  bool _isLoading = true;
  String? _error;

  // ── Filtros ───────────────────────────────────────────────────────────────
  bool _showFilters = false;
  final _searchController = TextEditingController();
  final _minController = TextEditingController();
  final _maxController = TextEditingController();

  String? _categoriaFiltro;
  String? _subcategoriaFiltro;
  DateTimeRange? _rangoFecha;

  static const List<String> _categorias = [
    'Todas',
    'alimentos',
    'salud',
    'transporte',
    'entretenimiento',
    'servicios',
    'otros',
  ];

  // subcategorías derivadas de los datos cargados
  List<String> get _subcategorias {
    final subs =
        _allReceipts
            .expand((r) => r.products.map((p) => p.subcategory))
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return ['Todas', ...subs];
  }

  // ── Carga de datos ────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    _minController.addListener(_applyFilters);
    _maxController.addListener(_applyFilters);
    _loadReceipts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  Future<void> _loadReceipts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final repo = ReceiptListRepository(http.Client());
    final data = await repo.getSavedData(widget.userId);

    setState(() {
      _isLoading = false;
      if (data != null) {
        _allReceipts = data;
        _filtered = data;
      } else {
        _error = 'No se pudieron cargar los recibos.';
      }
    });
  }

  // ── Filtrado ──────────────────────────────────────────────────────────────
  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    final minVal = double.tryParse(_minController.text);
    final maxVal = double.tryParse(_maxController.text);
    final catActiva =
        (_categoriaFiltro == null || _categoriaFiltro == 'Todas')
            ? null
            : _categoriaFiltro;
    final subActiva =
        (_subcategoriaFiltro == null || _subcategoriaFiltro == 'Todas')
            ? null
            : _subcategoriaFiltro;

    setState(() {
      _filtered =
          _allReceipts.where((r) {
            // Búsqueda por nombre
            if (query.isNotEmpty && !r.name.toLowerCase().contains(query)) {
              return false;
            }
            // Categoría
            if (catActiva != null && r.primaryCategory != catActiva)
              return false;
            // Subcategoría
            if (subActiva != null && r.primarySubcategory != subActiva) {
              return false;
            }
            // Rango de fecha
            if (_rangoFecha != null) {
              final fecha = DateTime.tryParse(r.date);
              if (fecha == null) return false;
              if (fecha.isBefore(_rangoFecha!.start) ||
                  fecha.isAfter(_rangoFecha!.end))
                return false;
            }
            // Rango de monto
            if (minVal != null && r.total < minVal) return false;
            if (maxVal != null && r.total > maxVal) return false;
            return true;
          }).toList();
    });
  }

  void _clearFilters() {
    _searchController.clear();
    _minController.clear();
    _maxController.clear();
    setState(() {
      _categoriaFiltro = null;
      _subcategoriaFiltro = null;
      _rangoFecha = null;
      _filtered = _allReceipts;
    });
  }

  // ── Tiempo relativo ───────────────────────────────────────────────────────
  String _timeAgo(String dateStr) {
    final fecha = DateTime.tryParse(dateStr);
    if (fecha == null) return '';
    final diff = DateTime.now().difference(fecha);
    if (diff.inDays == 0) return 'Hoy';
    if (diff.inDays == 1) return 'Hace 1 día';
    if (diff.inDays < 30) return 'Hace ${diff.inDays} días';
    if (diff.inDays < 365) return 'Hace ${(diff.inDays / 30).floor()} mes(es)';
    return 'Hace ${(diff.inDays / 365).floor()} año(s)';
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
        'Recibos',
        style: TextStyle(
          color: Color(0xFF123E6B),
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: ElevatedButton.icon(
            onPressed: () async {
              final refresh = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ManualEntry(id: widget.userId),
                ),
              );
              if (refresh == true) _loadReceipts();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF123E6B),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.add, color: Colors.white, size: 16),
            label: const Text(
              'Agregar',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1B8FAF)),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadReceipts,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReceipts,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildSearchBar()),
          SliverToBoxAdapter(child: _buildFiltrosToggle()),
          if (_showFilters) SliverToBoxAdapter(child: _buildFiltrosPanel()),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          if (_filtered.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Text(
                  'No se encontraron recibos.',
                  style: TextStyle(color: Color(0xFF6E8BA6)),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _receiptCard(_filtered[index]),
                childCount: _filtered.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  // ── Barra de búsqueda ─────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(fontSize: 14, color: Color(0xFF123E6B)),
        decoration: InputDecoration(
          hintText: 'Buscar por nombre del establecimiento',
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFB0BEC5)),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF6E8BA6),
            size: 20,
          ),
          suffixIcon:
              _searchController.text.isNotEmpty
                  ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      color: Color(0xFF6E8BA6),
                      size: 18,
                    ),
                    onPressed: () {
                      _searchController.clear();
                    },
                  )
                  : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDDE3EA)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1B8FAF), width: 1.5),
          ),
        ),
      ),
    );
  }

  // ── Toggle filtros ────────────────────────────────────────────────────────
  Widget _buildFiltrosToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => setState(() => _showFilters = !_showFilters),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFDDE3EA)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_list,
                    size: 16,
                    color: Color(0xFF123E6B),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Filtros',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF123E6B),
                    ),
                  ),
                  if (_hasActiveFilters()) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1B8FAF),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_hasActiveFilters()) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _clearFilters,
              child: const Text(
                'Limpiar',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF1B8FAF),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _hasActiveFilters() =>
      _categoriaFiltro != null ||
      _subcategoriaFiltro != null ||
      _rangoFecha != null ||
      _minController.text.isNotEmpty ||
      _maxController.text.isNotEmpty;

  // ── Panel de filtros ──────────────────────────────────────────────────────
  Widget _buildFiltrosPanel() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Categoría
          _filterLabel('Categoria'),
          const SizedBox(height: 6),
          _chipDropdown(
            value: _categoriaFiltro ?? 'Todas',
            items: _categorias,
            onChanged: (v) {
              setState(() {
                _categoriaFiltro = v == 'Todas' ? null : v;
                _subcategoriaFiltro = null;
              });
              _applyFilters();
            },
          ),

          const SizedBox(height: 14),

          // Subcategorías
          _filterLabel('Subcategorias'),
          const SizedBox(height: 6),
          _chipDropdown(
            value: _subcategoriaFiltro ?? 'Todas',
            items: _subcategorias,
            onChanged: (v) {
              setState(() => _subcategoriaFiltro = v == 'Todas' ? null : v);
              _applyFilters();
            },
          ),

          const SizedBox(height: 14),

          // Rango por fecha
          _filterLabel('Rango por fecha'),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickDateRange,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFDDE3EA)),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 16,
                    color: Color(0xFF6E8BA6),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _rangoFecha == null
                        ? 'Elige un intervalo de fechas'
                        : '${_fmt(_rangoFecha!.start)}  →  ${_fmt(_rangoFecha!.end)}',
                    style: TextStyle(
                      fontSize: 13,
                      color:
                          _rangoFecha == null
                              ? const Color(0xFFB0BEC5)
                              : const Color(0xFF123E6B),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Rango por monto total
          _filterLabel('Rango por monto total'),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _montoField(controller: _minController, hint: 'Mínimo'),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('-', style: TextStyle(color: Color(0xFF6E8BA6))),
              ),
              Expanded(
                child: _montoField(controller: _maxController, hint: 'Máximo'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: _rangoFecha,
    );
    if (range != null) {
      setState(() => _rangoFecha = range);
      _applyFilters();
    }
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  // ── Tarjeta de recibo ─────────────────────────────────────────────────────
  Widget _receiptCard(ReceiptListItem r) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fila superior: nombre | badge tiempo | total
          Row(
            children: [
              Expanded(
                child: Text(
                  r.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123E6B),
                  ),
                ),
              ),
              if (r.date.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF123E6B),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _timeAgo(r.date),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              const SizedBox(width: 10),
              Text(
                '\$${r.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123E6B),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Categoría
          if (r.primaryCategory.isNotEmpty)
            Text(
              r.primaryCategory[0].toUpperCase() +
                  r.primaryCategory.substring(1),
              style: const TextStyle(fontSize: 13, color: Color(0xFF6E8BA6)),
            ),

          // Fecha formateada
          if (r.date.isNotEmpty)
            Text(
              _formatDate(r.date),
              style: const TextStyle(fontSize: 12, color: Color(0xFFB0BEC5)),
            ),

          // Ver más
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _showReceiptDetail(r),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Ver mas',
                style: TextStyle(color: Color(0xFF1B8FAF), fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    final d = DateTime.tryParse(dateStr);
    if (d == null) return dateStr;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  // ── Detalle de recibo (bottom sheet) ──────────────────────────────────────
  void _showReceiptDetail(ReceiptListItem r) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReceiptDetails(receipt: r)),
    );
  }

  // ── Helpers UI ────────────────────────────────────────────────────────────
  Widget _filterLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Color(0xFF123E6B),
    ),
  );

  Widget _chipDropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      style: const TextStyle(fontSize: 13, color: Color(0xFF123E6B)),
      isExpanded: false,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
        fillColor: const Color(0xFFF4F7FA),
        isDense: true,
      ),
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _montoField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      style: const TextStyle(fontSize: 13, color: Color(0xFF123E6B)),
      decoration: InputDecoration(
        prefixText: '\$ ',
        prefixStyle: const TextStyle(fontSize: 13, color: Color(0xFF6E8BA6)),
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFB0BEC5)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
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
}

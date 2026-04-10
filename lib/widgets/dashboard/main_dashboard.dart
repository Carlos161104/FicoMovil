import 'package:fico_uno/controllers/dashboard_repository.dart';
import 'package:fico_uno/models/dashboard_model.dart';
import 'package:fico_uno/models/receipt_list_model.dart';
import 'package:fico_uno/widgets/dashboard/acciones_card.dart';
import 'package:fico_uno/widgets/dashboard/actions/manual_entry.dart';
import 'package:fico_uno/widgets/dashboard/actions/recipe_details.dart';
import 'package:fico_uno/widgets/dashboard/actions/recipe_list.dart';
import 'package:fico_uno/widgets/dashboard/actions/report_generator.dart';
import 'package:fico_uno/widgets/dashboard/total_gastos_card.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MainDashboard extends StatefulWidget {
  final int id;

  const MainDashboard({super.key, this.id = 0});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  DashboardData? _dashboardData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final repository = DashboardRepository(http.Client());
    final data = await repository.getDashboard(widget.id);

    setState(() {
      _isLoading = false;
      if (data != null) {
        _dashboardData = data;
      } else {
        _error = 'No se pudo cargar la información.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  AppBar _buildAppBar() {
    final String name = _dashboardData?.name ?? '...';
    String nombre = name.split(' ')[0];

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Image.asset('assets/images/ficologo.webp', width: 40, height: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bienvenido, $nombre',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF123E6B),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFF6E8BA6)),
            onPressed: () {},
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF4CAF50), width: 2),
            ),
            child: const Icon(Icons.person, color: Color(0xFF4CAF50), size: 20),
          ),
          const SizedBox(width: 8),
        ],
      ),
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
            Text(
              _error!,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _loadDashboard();
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        setState(() => _isLoading = true);
        await _loadDashboard();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TotalGastosCard(data: _dashboardData!),
            const SizedBox(height: 16),
            AccionesCard(
              onVerRecibos: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReceiptList(userId: widget.id),
                  ),
                );
              },
              onGenerarReporte: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReportGenerator(userId: widget.id),
                  ),
                );
              },
              onEntradaManual: () async {
                final refresh = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ManualEntry(id: widget.id)),
                );
                if (refresh == true) _loadDashboard();
              },
              onEscanearTicket: () {},
            ),
            const SizedBox(height: 16),
            _buildPromedioCard(),
            const SizedBox(height: 16),
            _buildCategoriasCard(),
            const SizedBox(height: 16),
            _buildRecibosRecientesCard(),
          ],
        ),
      ),
    );
  }

  // ── Promedio por recibo ────────────────────────────────────────────────────

  Widget _buildPromedioCard() {
    final average = _dashboardData!.average;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Promedio por recibo',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123E6B),
                ),
              ),
              const Icon(Icons.bar_chart, color: Color(0xFF6E8BA6), size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '\$${average.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123E6B),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Por compra',
            style: TextStyle(fontSize: 13, color: Color(0xFF6E8BA6)),
          ),
        ],
      ),
    );
  }

  // ── Gastos por categoría ───────────────────────────────────────────────────

  static const List<Color> _categoryColors = [
    Color(0xFF4CAF50),
    Color(0xFF9C27B0),
    Color(0xFF2196F3),
    Color(0xFFFF9800),
    Color(0xFFF44336),
    Color(0xFF00BCD4),
    Color(0xFF795548),
    Color(0xFF607D8B),
  ];

  Widget _buildCategoriasCard() {
    final categories = _dashboardData!.categoriesDto;
    final grandTotal = categories.fold<double>(0, (sum, c) => sum + c.total);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gastos por categoría',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123E6B),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tu distribución de gastos en el mes',
            style: TextStyle(fontSize: 12, color: Color(0xFF6E8BA6)),
          ),
          const SizedBox(height: 16),
          if (grandTotal == 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Sin gastos registrados este mes.',
                style: TextStyle(color: Color(0xFF6E8BA6), fontSize: 13),
              ),
            )
          else
            ...categories.asMap().entries.map((entry) {
              final index = entry.key;
              final cat = entry.value;
              final pct = grandTotal > 0 ? (cat.total / grandTotal) * 100 : 0.0;
              final color = _categoryColors[index % _categoryColors.length];
              final name = cat.name[0].toUpperCase() + cat.name.substring(1);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(name, style: const TextStyle(fontSize: 13)),
                    ),
                    Text(
                      '${pct.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6E8BA6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '\$${cat.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF123E6B),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ── Recibos recientes ──────────────────────────────────────────────────────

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

  // Convierte ReceiptDto → ReceiptListItem para navegar a ReceiptDetails
  ReceiptListItem _dtoToListItem(ReceiptDto dto) => ReceiptListItem(
    id: dto.id,
    name: dto.name ?? '',
    date: dto.date ?? '',
    total: dto.total ?? 0,
    paymentMethod: dto.paymentMethod ?? '',
    s3Key: dto.s3Key ?? '',
    products: dto.products ?? [],
  );

  Widget _buildRecibosRecientesCard() {
    final allReceipts = _dashboardData!.receiptsDto;

    // Ordenar por fecha descendente y tomar los últimos 3
    final sorted = [...allReceipts]..sort((a, b) {
      final da = DateTime.tryParse(a.date ?? '') ?? DateTime(2000);
      final db = DateTime.tryParse(b.date ?? '') ?? DateTime(2000);
      return db.compareTo(da);
    });
    final recientes = sorted.take(3).toList();

    // Total de recibos del mes actual
    final now = DateTime.now();
    final totalDelMes =
        allReceipts.where((r) {
          final d = DateTime.tryParse(r.date ?? '');
          return d != null && d.month == now.month && d.year == now.year;
        }).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado
          const Text(
            'Recibos recientes',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF123E6B),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Los últimos recibos procesados',
            style: TextStyle(fontSize: 12, color: Color(0xFF6E8BA6)),
          ),
          const SizedBox(height: 16),

          // Contador de tickets del mes
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDDE3EA)),
            ),
            child: Row(
              children: [
                Text(
                  '$totalDelMes',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123E6B),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF123E6B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 2),
                          Text(
                            'Este mes',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tickets procesados',
                      style: TextStyle(fontSize: 13, color: Color(0xFF6E8BA6)),
                    ),
                  ],
                ),
                const Spacer(),
                const Icon(
                  Icons.receipt_outlined,
                  color: Color(0xFF6E8BA6),
                  size: 20,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Lista de los últimos 3 recibos
          if (recientes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No hay recibos registrados.',
                style: TextStyle(color: Color(0xFF6E8BA6), fontSize: 13),
              ),
            )
          else
            ...recientes.map((r) => _recentReceiptRow(r)),

          const SizedBox(height: 8),

          // Botón Ver todos
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReceiptList(userId: widget.id),
                  ),
                );
              },
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFF4F7FA),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: Color(0xFFDDE3EA)),
                ),
              ),
              child: const Text(
                'Ver todos',
                style: TextStyle(
                  color: Color(0xFF123E6B),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentReceiptRow(ReceiptDto r) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReceiptDetails(receipt: _dtoToListItem(r)),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDDE3EA)),
        ),
        child: Row(
          children: [
            // Ícono
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.receipt_outlined,
                color: Color(0xFF6E8BA6),
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            // Nombre y categoría
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.name ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF123E6B),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Sin categoría',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6E8BA6)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Total y badge tiempo
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${(r.total ?? 0).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123E6B),
                  ),
                ),
                const SizedBox(height: 4),
                if (r.date != null && r.date!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF123E6B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _timeAgo(r.date!),
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/accessibility_provider.dart';
import '../../services/vibration_service.dart';
import '../../widgets/visual_alert_banner.dart';

class VendorOrdersScreen extends StatefulWidget {
  const VendorOrdersScreen({super.key});

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<OrderModel> _orders;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _orders = sampleOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<OrderModel> get _active => _orders
      .where((o) => o.status == OrderStatus.enCocina || o.status == OrderStatus.preparando)
      .toList();

  List<OrderModel> get _ready => _orders
      .where((o) => o.status == OrderStatus.listo)
      .toList();

  List<OrderModel> get _history => _orders
      .where((o) => o.status == OrderStatus.entregado || o.status == OrderStatus.cancelado)
      .toList();

  void _advanceStatus(OrderModel order) {
    setState(() {
      switch (order.status) {
        case OrderStatus.enCocina:
          order.status = OrderStatus.preparando;
          break;
        case OrderStatus.preparando:
          order.status = OrderStatus.listo;
          break;
        case OrderStatus.listo:
          order.status = OrderStatus.entregado;
          break;
        default:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessibilityProvider>();

    return Scaffold(
      backgroundColor: access.backgroundColor,
      appBar: AppBar(
        backgroundColor: access.primaryColor,
        foregroundColor: Colors.white,
        title: Text(
          'Recepción de pedidos',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20 * access.textScaleFactor),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Activos'),
                  if (_active.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                      child: Text('${_active.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Listos'),
                  if (_ready.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(10)),
                      child: Text('${_ready.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
            const Tab(text: 'Historial'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrderList(_active, access, showActions: true),
          _buildOrderList(_ready, access, showDeliver: true),
          _buildHistoryList(access),
        ],
      ),
    );
  }

  // ── Lista de pedidos ──────────────────────────────────────────────────────

  Widget _buildOrderList(List<OrderModel> orders, AccessibilityProvider access,
      {bool showActions = false, bool showDeliver = false}) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: access.secondaryTextColor),
            const SizedBox(height: 12),
            Text(
              'Sin pedidos aquí',
              style: TextStyle(fontSize: 16 * access.textScaleFactor, color: access.secondaryTextColor),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _OrderCard(
        order: orders[index],
        access: access,
        showActions: showActions,
        showDeliver: showDeliver,
        onAdvance: () {
          _advanceStatus(orders[index]);
          VibrationService.success();
          if (!mounted) return;
          VisualAlertBanner.show(
            context,
            message: 'Pedido #${orders[index].orderNumber}: ${orders[index].statusLabel}',
            type: AlertType.success,
          );
        },
      ),
    );
  }

  // ── Historial con resumen ─────────────────────────────────────────────────

  Widget _buildHistoryList(AccessibilityProvider access) {
    // Resumen del día
    final entregados = _history.where((o) => o.status == OrderStatus.entregado).length;
    final cancelados = _history.where((o) => o.status == OrderStatus.cancelado).length;
    final totalVentas = _history
        .where((o) => o.status == OrderStatus.entregado)
        .fold<double>(0, (sum, o) => sum + o.total);

    return Column(
      children: [
        // Resumen
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: access.cardColor,
            borderRadius: BorderRadius.circular(14),
            border: access.highContrast ? Border.all(color: Colors.white24) : null,
            boxShadow: [if (!access.highContrast) BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Resumen del día',
                  style: TextStyle(fontSize: 15 * access.textScaleFactor, fontWeight: FontWeight.w700, color: access.textColor)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _SummaryChip(value: '$entregados', label: 'Entregados', color: const Color(0xFF2E7D32), access: access),
                  _SummaryChip(value: '$cancelados', label: 'Cancelados', color: Colors.red.shade600, access: access),
                  _SummaryChip(value: '\$${totalVentas.toStringAsFixed(0)}', label: 'Ventas', color: access.primaryColor, access: access),
                ],
              ),
            ],
          ),
        ),

        // Lista
        Expanded(
          child: _history.isEmpty
              ? Center(
                  child: Text('Sin historial todavía',
                      style: TextStyle(color: access.secondaryTextColor, fontSize: 15 * access.textScaleFactor)))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: _history.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _OrderCard(
                    order: _history[index],
                    access: access,
                    showActions: false,
                    showDeliver: false,
                    onAdvance: () {},
                  ),
                ),
        ),
      ],
    );
  }
}

// ── Tarjeta de pedido ─────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final AccessibilityProvider access;
  final bool showActions;
  final bool showDeliver;
  final VoidCallback onAdvance;

  const _OrderCard({
    required this.order,
    required this.access,
    required this.showActions,
    required this.showDeliver,
    required this.onAdvance,
  });

  Color get _statusColor {
    switch (order.status) {
      case OrderStatus.enCocina:   return const Color(0xFFE65100);
      case OrderStatus.preparando: return const Color(0xFF1565C0);
      case OrderStatus.listo:      return const Color(0xFF2E7D32);
      case OrderStatus.entregado:  return Colors.grey;
      case OrderStatus.cancelado:  return Colors.red;
    }
  }

  String get _actionLabel {
    switch (order.status) {
      case OrderStatus.enCocina:   return 'Marcar: Preparando';
      case OrderStatus.preparando: return 'Marcar: Listo';
      case OrderStatus.listo:      return 'Marcar: Entregado';
      default:                     return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: access.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: access.highContrast ? Border.all(color: Colors.white24) : null,
        boxShadow: [if (!access.highContrast) BoxShadow(color: Colors.black.withAlpha(14), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: access.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('#${order.orderNumber}',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15 * access.textScaleFactor)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.userName,
                          style: TextStyle(fontSize: 14 * access.textScaleFactor, fontWeight: FontWeight.w600, color: access.textColor)),
                      Text(order.timeLabel,
                          style: TextStyle(fontSize: 11 * access.textScaleFactor, color: access.secondaryTextColor)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _statusColor.withAlpha(80)),
                  ),
                  child: Text(order.statusLabel,
                      style: TextStyle(color: _statusColor, fontWeight: FontWeight.w700, fontSize: 12 * access.textScaleFactor)),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: access.highContrast ? Colors.white12 : Colors.grey.shade200, height: 1),
            const SizedBox(height: 10),

            // Productos
            ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Text(item.emoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item.productName,
                          style: TextStyle(fontSize: 13 * access.textScaleFactor, color: access.textColor))),
                      Text('x${item.quantity}',
                          style: TextStyle(fontSize: 13 * access.textScaleFactor, color: access.secondaryTextColor)),
                      const SizedBox(width: 8),
                      Text('\$${item.subtotal.toStringAsFixed(0)}',
                          style: TextStyle(fontSize: 13 * access.textScaleFactor, fontWeight: FontWeight.w600, color: access.primaryColor)),
                    ],
                  ),
                )),

            const SizedBox(height: 8),
            Divider(color: access.highContrast ? Colors.white12 : Colors.grey.shade200, height: 1),
            const SizedBox(height: 8),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: TextStyle(fontSize: 14 * access.textScaleFactor, fontWeight: FontWeight.w700, color: access.textColor)),
                Text('\$${order.total.toStringAsFixed(0)}',
                    style: TextStyle(fontSize: 16 * access.textScaleFactor, fontWeight: FontWeight.w900, color: access.primaryColor)),
              ],
            ),

            // Botón de acción
            if (showActions || showDeliver) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _statusColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onPressed: onAdvance,
                  child: Text(_actionLabel,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13 * access.textScaleFactor)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final AccessibilityProvider access;
  const _SummaryChip({required this.value, required this.label, required this.color, required this.access});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22 * access.textScaleFactor, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: TextStyle(fontSize: 11 * access.textScaleFactor, color: access.secondaryTextColor)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../providers/accessibility_provider.dart';
import '../../widgets/visual_alert_banner.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessibilityProvider>();
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: access.backgroundColor,
      appBar: AppBar(
        backgroundColor: access.primaryColor,
        foregroundColor: Colors.white,
        title: Text('Configuración',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20 * access.textScaleFactor)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          // ── Inventario ────────────────────────────────────────────────────
          _SectionHeader(title: 'Inventario', icon: Icons.inventory_2_outlined, access: access),
          const SizedBox(height: 12),
          _buildInventoryCard(context, admin, access),

          const SizedBox(height: 24),

          // ── Horario de atención ───────────────────────────────────────────
          _SectionHeader(title: 'Horario de atención', icon: Icons.access_time_outlined, access: access),
          const SizedBox(height: 12),
          _buildScheduleCard(context, admin, access),

          const SizedBox(height: 24),

          // ── Recepción de pedidos ──────────────────────────────────────────
          _SectionHeader(title: 'Recepción de pedidos', icon: Icons.receipt_long_outlined, access: access),
          const SizedBox(height: 12),
          _buildOrdersCard(admin, access),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ── Tarjeta de inventario ─────────────────────────────────────────────────

  Widget _buildInventoryCard(BuildContext context, AdminProvider admin, AccessibilityProvider access) {
    final total = admin.products.length;
    final available = admin.products.where((p) => p.isAvailable).length;
    final unavailable = total - available;

    return _SettingsCard(
      access: access,
      child: Column(
        children: [
          _InfoRow(label: 'Total de productos', value: '$total', access: access),
          _Divider(access: access),
          _InfoRow(label: 'Disponibles', value: '$available', valueColor: const Color(0xFF2E7D32), access: access),
          _Divider(access: access),
          _InfoRow(label: 'No disponibles', value: '$unavailable', valueColor: Colors.red.shade600, access: access),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: access.primaryColor),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: Icon(Icons.restaurant_menu_outlined, color: access.primaryColor, size: 18),
              label: Text('Ir a gestión del menú',
                  style: TextStyle(color: access.primaryColor, fontSize: 13 * access.textScaleFactor)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tarjeta de horario ────────────────────────────────────────────────────

  Widget _buildScheduleCard(BuildContext context, AdminProvider admin, AccessibilityProvider access) {
    return _SettingsCard(
      access: access,
      child: Column(
        children: [
          // Estado actual
          Row(
            children: [
              Icon(
                admin.isOpen ? Icons.check_circle : Icons.cancel,
                color: admin.isOpen ? const Color(0xFF2E7D32) : Colors.red.shade600,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                admin.isOpen ? 'Cafetería abierta' : 'Cafetería cerrada',
                style: TextStyle(
                  fontSize: 14 * access.textScaleFactor,
                  fontWeight: FontWeight.w600,
                  color: admin.isOpen ? const Color(0xFF2E7D32) : Colors.red.shade600,
                ),
              ),
              const Spacer(),
              Switch(
                value: admin.isOpen,
                activeThumbColor: access.primaryColor,
                onChanged: (_) => admin.toggleCafeteria(),
              ),
            ],
          ),
          _Divider(access: access),

          // Hora de apertura
          _TimeRow(
            label: 'Hora de apertura',
            time: admin.openTime,
            access: access,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: admin.openTime,
              );
              if (picked != null) {
                admin.setOpenTime(picked);
                if (context.mounted) {
                  VisualAlertBanner.show(
                    context,
                    message: 'Hora de apertura actualizada',
                    type: AlertType.success,
                  );
                }
              }
            },
          ),
          _Divider(access: access),

          // Hora de cierre
          _TimeRow(
            label: 'Hora de cierre',
            time: admin.closeTime,
            access: access,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: admin.closeTime,
              );
              if (picked != null) {
                admin.setCloseTime(picked);
                if (context.mounted) {
                  VisualAlertBanner.show(
                    context,
                    message: 'Hora de cierre actualizada',
                    type: AlertType.success,
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  // ── Tarjeta de pedidos ────────────────────────────────────────────────────

  Widget _buildOrdersCard(AdminProvider admin, AccessibilityProvider access) {
    return _SettingsCard(
      access: access,
      child: Column(
        children: [
          _InfoRow(label: 'Pedidos recibidos hoy', value: '12', access: access),
          _Divider(access: access),
          _InfoRow(label: 'En proceso', value: '3', valueColor: const Color(0xFFE65100), access: access),
          _Divider(access: access),
          _InfoRow(label: 'Completados', value: '9', valueColor: const Color(0xFF2E7D32), access: access),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final AccessibilityProvider access;
  const _SectionHeader({required this.title, required this.icon, required this.access});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: access.primaryColor),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontSize: 16 * access.textScaleFactor, fontWeight: FontWeight.w700, color: access.primaryColor)),
        const SizedBox(width: 8),
        Expanded(child: Divider(color: access.primaryColor.withAlpha(60))),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  final AccessibilityProvider access;
  const _SettingsCard({required this.child, required this.access});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: access.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: access.highContrast ? Border.all(color: Colors.white24) : null,
        boxShadow: [if (!access.highContrast) BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final AccessibilityProvider access;
  const _InfoRow({required this.label, required this.value, this.valueColor, required this.access});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14 * access.textScaleFactor, color: access.secondaryTextColor)),
          Text(value, style: TextStyle(fontSize: 15 * access.textScaleFactor, fontWeight: FontWeight.w700, color: valueColor ?? access.textColor)),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final AccessibilityProvider access;
  final VoidCallback onTap;
  const _TimeRow({required this.label, required this.time, required this.access, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'a.m.' : 'p.m.';
    final timeStr = '$hour:${time.minute.toString().padLeft(2, '0')} $period';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14 * access.textScaleFactor, color: access.secondaryTextColor)),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: access.primaryColor.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: access.primaryColor.withAlpha(80)),
              ),
              child: Row(
                children: [
                  Text(timeStr, style: TextStyle(fontSize: 14 * access.textScaleFactor, fontWeight: FontWeight.w700, color: access.primaryColor)),
                  const SizedBox(width: 6),
                  Icon(Icons.edit_outlined, size: 14, color: access.primaryColor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final AccessibilityProvider access;
  const _Divider({required this.access});

  @override
  Widget build(BuildContext context) {
    return Divider(color: access.highContrast ? Colors.white12 : Colors.grey.shade200, height: 16);
  }
}

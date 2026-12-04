import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notification_model.dart';
import '../../providers/accessibility_provider.dart';
import '../../services/vibration_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<NotificationModel> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = sampleNotifications();
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  void _markAllAsRead() {
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
  }

  void _markAsRead(NotificationModel n) {
    setState(() => n.isRead = true);
  }

  void _deleteNotification(NotificationModel n) {
    setState(() => _notifications.remove(n));
  }

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessibilityProvider>();

    return Scaffold(
      backgroundColor: access.backgroundColor,
      appBar: _buildAppBar(access),
      body: _notifications.isEmpty
          ? _buildEmpty(access)
          : _buildList(access),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(AccessibilityProvider access) {
    return AppBar(
      backgroundColor: access.primaryColor,
      foregroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          Text(
            'Notificaciones',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20 * access.textScaleFactor,
            ),
          ),
          if (_unreadCount > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$_unreadCount',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12 * access.textScaleFactor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        if (_unreadCount > 0)
          TextButton(
            onPressed: _markAllAsRead,
            child: Text(
              'Leer todas',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13 * access.textScaleFactor,
              ),
            ),
          ),
      ],
    );
  }

  // ── Lista vacía ───────────────────────────────────────────────────────────

  Widget _buildEmpty(AccessibilityProvider access) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_outlined,
            size: 90,
            color: access.secondaryTextColor,
          ),
          const SizedBox(height: 20),
          Text(
            'Sin notificaciones',
            style: TextStyle(
              fontSize: 20 * access.textScaleFactor,
              fontWeight: FontWeight.w700,
              color: access.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Aquí aparecerán los avisos\nde tus pedidos y el menú',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14 * access.textScaleFactor,
              color: access.secondaryTextColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Lista de notificaciones ───────────────────────────────────────────────

  Widget _buildList(AccessibilityProvider access) {
    // Separar no leídas y leídas
    final unread = _notifications.where((n) => !n.isRead).toList();
    final read = _notifications.where((n) => n.isRead).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        if (unread.isNotEmpty) ...[
          _buildSectionLabel('Nuevas', access),
          ...unread.map((n) => _NotificationTile(
                notification: n,
                access: access,
                onTap: () async {
                  _markAsRead(n);
                  if (access.vibrationEnabled) await VibrationService.light();
                },
                onDismiss: () => _deleteNotification(n),
              )),
          const SizedBox(height: 8),
        ],
        if (read.isNotEmpty) ...[
          _buildSectionLabel('Anteriores', access),
          ...read.map((n) => _NotificationTile(
                notification: n,
                access: access,
                onTap: () {},
                onDismiss: () => _deleteNotification(n),
              )),
        ],
      ],
    );
  }

  Widget _buildSectionLabel(String label, AccessibilityProvider access) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13 * access.textScaleFactor,
          fontWeight: FontWeight.w700,
          color: access.secondaryTextColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ── Tarjeta de notificación ───────────────────────────────────────────────────

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final AccessibilityProvider access;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationTile({
    required this.notification,
    required this.access,
    required this.onTap,
    required this.onDismiss,
  });

  Color get _typeColor {
    switch (notification.type) {
      case NotificationType.order:
        return access.primaryColor;
      case NotificationType.menu:
        return const Color(0xFF6A1E55);
      case NotificationType.schedule:
        return const Color(0xFF1565C0);
      case NotificationType.promo:
        return const Color(0xFFE65100);
    }
  }

  IconData get _typeIcon {
    switch (notification.type) {
      case NotificationType.order:
        return Icons.receipt_long_outlined;
      case NotificationType.menu:
        return Icons.restaurant_menu_outlined;
      case NotificationType.schedule:
        return Icons.access_time_outlined;
      case NotificationType.promo:
        return Icons.local_offer_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.shade400,
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          decoration: BoxDecoration(
            color: notification.isRead
                ? access.cardColor
                : access.highContrast
                    ? const Color(0xFF1A2A1A)
                    : const Color(0xFFEEF7EC),
            borderRadius: BorderRadius.circular(14),
            border: !notification.isRead
                ? Border.all(color: access.primaryColor.withAlpha(100))
                : access.highContrast
                    ? Border.all(color: Colors.white12)
                    : null,
            boxShadow: [
              if (!access.highContrast)
                BoxShadow(
                  color: Colors.black.withAlpha(notification.isRead ? 10 : 18),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ícono con color del tipo
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: _typeColor.withAlpha(access.highContrast ? 60 : 25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_typeIcon, color: _typeColor, size: 22),
                ),

                const SizedBox(width: 12),

                // Contenido
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 14 * access.textScaleFactor,
                                fontWeight: notification.isRead
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                color: access.textColor,
                              ),
                            ),
                          ),
                          // Punto de no leído
                          if (!notification.isRead)
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: access.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 13 * access.textScaleFactor,
                          color: access.secondaryTextColor,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.timeLabel,
                        style: TextStyle(
                          fontSize: 11 * access.textScaleFactor,
                          color: access.secondaryTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

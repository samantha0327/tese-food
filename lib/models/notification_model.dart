enum NotificationType { order, menu, schedule, promo }

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime time;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.time,
    this.isRead = false,
  });

  String get timeLabel {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    return 'Hace ${diff.inDays} días';
  }
}

/// Notificaciones de ejemplo para la demo
List<NotificationModel> sampleNotifications() {
  final now = DateTime.now();
  return [
    NotificationModel(
      id: 'n1',
      title: '¡Tu pedido está listo!',
      message: 'Tu pedido #015 está listo para recoger en la cafetería.',
      type: NotificationType.order,
      time: now.subtract(const Duration(minutes: 5)),
    ),
    NotificationModel(
      id: 'n2',
      title: 'Menú actualizado',
      message: 'El menú ha sido actualizado. ¡Revisa los nuevos productos!',
      type: NotificationType.menu,
      time: now.subtract(const Duration(hours: 1)),
      isRead: true,
    ),
    NotificationModel(
      id: 'n3',
      title: 'Horario de atención',
      message: 'Hoy atendemos de 7:00 a.m. a 3:00 p.m.',
      type: NotificationType.schedule,
      time: now.subtract(const Duration(hours: 3)),
      isRead: true,
    ),
    NotificationModel(
      id: 'n4',
      title: '¡Promoción del día!',
      message: 'Café americano a \$20 hoy solamente. ¡Aprovecha!',
      type: NotificationType.promo,
      time: now.subtract(const Duration(hours: 5)),
      isRead: true,
    ),
    NotificationModel(
      id: 'n5',
      title: 'Pedido en preparación',
      message: 'Tu pedido #014 está siendo preparado. Tiempo estimado: 10 min.',
      type: NotificationType.order,
      time: now.subtract(const Duration(days: 1)),
      isRead: true,
    ),
  ];
}

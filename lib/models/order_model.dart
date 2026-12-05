enum OrderStatus { enCocina, preparando, listo, entregado, cancelado }

class OrderItemModel {
  final String productName;
  final String emoji;
  final int quantity;
  final double unitPrice;

  const OrderItemModel({
    required this.productName,
    required this.emoji,
    required this.quantity,
    required this.unitPrice,
  });

  double get subtotal => unitPrice * quantity;
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String userName;
  final List<OrderItemModel> items;
  final DateTime createdAt;
  OrderStatus status;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userName,
    required this.items,
    required this.createdAt,
    this.status = OrderStatus.enCocina,
  });

  double get total => items.fold(0, (sum, item) => sum + item.subtotal);

  String get statusLabel {
    switch (status) {
      case OrderStatus.enCocina:   return 'En cocina';
      case OrderStatus.preparando: return 'Preparando';
      case OrderStatus.listo:      return 'Listo';
      case OrderStatus.entregado:  return 'Entregado';
      case OrderStatus.cancelado:  return 'Cancelado';
    }
  }

  String get timeLabel {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24)   return 'Hace ${diff.inHours} h';
    return 'Hace ${diff.inDays} días';
  }
}

/// Pedidos de ejemplo para demo
List<OrderModel> sampleOrders() {
  final now = DateTime.now();
  return [
    OrderModel(
      id: 'o1', orderNumber: '015', userName: 'Carlos López',
      createdAt: now.subtract(const Duration(minutes: 5)),
      status: OrderStatus.listo,
      items: [
        const OrderItemModel(productName: 'Latte', emoji: '🥛', quantity: 1, unitPrice: 35),
        const OrderItemModel(productName: 'Panini', emoji: '🥪', quantity: 1, unitPrice: 45),
      ],
    ),
    OrderModel(
      id: 'o2', orderNumber: '014', userName: 'Samantha García',
      createdAt: now.subtract(const Duration(minutes: 15)),
      status: OrderStatus.preparando,
      items: [
        const OrderItemModel(productName: 'Café americano', emoji: '☕', quantity: 2, unitPrice: 25),
        const OrderItemModel(productName: 'Muffin de chocolate', emoji: '🧁', quantity: 1, unitPrice: 22),
      ],
    ),
    OrderModel(
      id: 'o3', orderNumber: '013', userName: 'Nicole Reyes',
      createdAt: now.subtract(const Duration(minutes: 30)),
      status: OrderStatus.entregado,
      items: [
        const OrderItemModel(productName: 'Ensalada', emoji: '🥗', quantity: 1, unitPrice: 40),
        const OrderItemModel(productName: 'Jugo de naranja', emoji: '🍊', quantity: 1, unitPrice: 25),
      ],
    ),
    OrderModel(
      id: 'o4', orderNumber: '012', userName: 'Brenda Vega',
      createdAt: now.subtract(const Duration(hours: 1)),
      status: OrderStatus.entregado,
      items: [
        const OrderItemModel(productName: 'Hotcakes', emoji: '🥞', quantity: 1, unitPrice: 40),
        const OrderItemModel(productName: 'Té verde', emoji: '🍵', quantity: 1, unitPrice: 20),
      ],
    ),
    OrderModel(
      id: 'o5', orderNumber: '011', userName: 'Thania Martínez',
      createdAt: now.subtract(const Duration(hours: 2)),
      status: OrderStatus.cancelado,
      items: [
        const OrderItemModel(productName: 'Quesadilla', emoji: '🫓', quantity: 2, unitPrice: 35),
      ],
    ),
  ];
}

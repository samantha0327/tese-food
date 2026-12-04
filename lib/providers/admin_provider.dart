import 'package:flutter/material.dart';
import '../models/product_model.dart';

class AdminProvider extends ChangeNotifier {
  // Lista mutable del menú para el admin
  final List<ProductModel> _products = List.from(ProductCatalog.all);

  // Horario de atención
  TimeOfDay _openTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _closeTime = const TimeOfDay(hour: 15, minute: 0);
  bool _isOpen = true;

  List<ProductModel> get products => List.unmodifiable(_products);
  TimeOfDay get openTime => _openTime;
  TimeOfDay get closeTime => _closeTime;
  bool get isOpen => _isOpen;

  String get openTimeLabel =>
      '${_openTime.hour}:${_openTime.minute.toString().padLeft(2, '0')} a.m.';
  String get closeTimeLabel =>
      '${_closeTime.hour == 12 ? 12 : _closeTime.hour - 12}:${_closeTime.minute.toString().padLeft(2, '0')} p.m.';

  // ── Gestión de productos ──────────────────────────────────────────────────

  void addProduct(ProductModel product) {
    _products.add(product);
    notifyListeners();
  }

  void updateProduct(ProductModel updated) {
    final index = _products.indexWhere((p) => p.id == updated.id);
    if (index >= 0) {
      _products[index] = updated;
      notifyListeners();
    }
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void toggleAvailability(String id) {
    final index = _products.indexWhere((p) => p.id == id);
    if (index >= 0) {
      _products[index] = _products[index].copyWith(
        isAvailable: !_products[index].isAvailable,
      );
      notifyListeners();
    }
  }

  // ── Gestión de horario ────────────────────────────────────────────────────

  void setOpenTime(TimeOfDay time) {
    _openTime = time;
    notifyListeners();
  }

  void setCloseTime(TimeOfDay time) {
    _closeTime = time;
    notifyListeners();
  }

  void toggleCafeteria() {
    _isOpen = !_isOpen;
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/accessibility_provider.dart';

class AdminMenuScreen extends StatelessWidget {
  const AdminMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessibilityProvider>();
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: access.backgroundColor,
      appBar: AppBar(
        backgroundColor: access.primaryColor,
        foregroundColor: Colors.white,
        title: Text('Gestión del menú',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20 * access.textScaleFactor)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: access.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Agregar producto', style: TextStyle(fontSize: 14 * access.textScaleFactor)),
        onPressed: () => _showProductDialog(context, access, admin, null),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          ...ProductCategory.values.map((cat) {
            final products = admin.products.where((p) => p.category == cat).toList();
            if (products.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    products.first.categoryLabel,
                    style: TextStyle(
                      fontSize: 15 * access.textScaleFactor,
                      fontWeight: FontWeight.w700,
                      color: access.primaryColor,
                    ),
                  ),
                ),
                ...products.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ProductAdminCard(
                        product: p,
                        access: access,
                        onEdit: () => _showProductDialog(context, access, admin, p),
                        onDelete: () => _confirmDelete(context, admin, p, access),
                        onToggle: () => admin.toggleAvailability(p.id),
                      ),
                    )),
              ],
            );
          }),
        ],
      ),
    );
  }

  // ── Diálogo agregar / editar ──────────────────────────────────────────────

  void _showProductDialog(BuildContext context, AccessibilityProvider access,
      AdminProvider admin, ProductModel? existing) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(text: existing?.price.toStringAsFixed(0) ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final emojiCtrl = TextEditingController(text: existing?.emoji ?? '🍽️');
    ProductCategory selectedCategory = existing?.category ?? ProductCategory.bebidas;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: access.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            existing == null ? 'Agregar producto' : 'Editar producto',
            style: TextStyle(color: access.textColor, fontWeight: FontWeight.bold, fontSize: 18 * access.textScaleFactor),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Emoji
                  TextFormField(
                    controller: emojiCtrl,
                    decoration: const InputDecoration(labelText: 'Emoji del producto'),
                    validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 10),
                  // Nombre
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre del producto'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 10),
                  // Precio
                  TextFormField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Precio (\$)', prefixText: '\$'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (double.tryParse(v) == null) return 'Número inválido';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  // Descripción
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 10),
                  // Categoría
                  DropdownButtonFormField<ProductCategory>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items: ProductCategory.values.map((c) {
                      final labels = {
                        ProductCategory.bebidas: 'Bebidas',
                        ProductCategory.alimentos: 'Alimentos',
                        ProductCategory.extras: 'Extras',
                      };
                      return DropdownMenuItem(value: c, child: Text(labels[c]!));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => selectedCategory = val);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancelar', style: TextStyle(color: access.secondaryTextColor)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: access.primaryColor),
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final product = ProductModel(
                  id: existing?.id ?? 'p${DateTime.now().millisecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  price: double.parse(priceCtrl.text),
                  category: selectedCategory,
                  description: descCtrl.text.trim(),
                  emoji: emojiCtrl.text.trim(),
                );
                if (existing == null) {
                  admin.addProduct(product);
                } else {
                  admin.updateProduct(product);
                }
                Navigator.of(ctx).pop();
              },
              child: Text(
                existing == null ? 'Agregar' : 'Guardar',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Confirmar eliminación ─────────────────────────────────────────────────

  void _confirmDelete(BuildContext context, AdminProvider admin,
      ProductModel product, AccessibilityProvider access) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: access.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('¿Eliminar producto?',
            style: TextStyle(color: access.textColor, fontWeight: FontWeight.bold)),
        content: Text('Se eliminará "${product.name}" del menú.',
            style: TextStyle(color: access.secondaryTextColor, fontSize: 14 * access.textScaleFactor)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancelar', style: TextStyle(color: access.secondaryTextColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () {
              admin.deleteProduct(product.id);
              Navigator.of(ctx).pop();
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── Tarjeta de producto admin ─────────────────────────────────────────────────

class _ProductAdminCard extends StatelessWidget {
  final ProductModel product;
  final AccessibilityProvider access;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggle;

  const _ProductAdminCard({
    required this.product,
    required this.access,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: product.isAvailable ? 1.0 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          color: access.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: access.highContrast ? Border.all(color: Colors.white24) : null,
          boxShadow: [
            if (!access.highContrast)
              BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Emoji
              Text(product.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: TextStyle(fontSize: 14 * access.textScaleFactor, fontWeight: FontWeight.w700, color: access.textColor)),
                    Text(product.priceLabel,
                        style: TextStyle(fontSize: 13 * access.textScaleFactor, color: access.primaryColor, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              // Acciones
              IconButton(icon: Icon(Icons.edit_outlined, color: access.primaryColor, size: 20), onPressed: onEdit),
              IconButton(icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 20), onPressed: onDelete),
              Switch(value: product.isAvailable, activeThumbColor: access.primaryColor, onChanged: (_) => onToggle()),
            ],
          ),
        ),
      ),
    );
  }
}

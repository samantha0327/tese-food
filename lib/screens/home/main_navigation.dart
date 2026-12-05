import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/accessibility_provider.dart';
import '../../providers/cart_provider.dart';
import 'home_screen.dart';
import '../menu/menu_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    MenuScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessibilityProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: access.cardColor,
          boxShadow: [
            if (!access.highContrast)
              BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 12, offset: const Offset(0, -4)),
          ],
          border: access.highContrast
              ? const Border(top: BorderSide(color: Colors.white24))
              : null,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Inicio', index: 0, current: _currentIndex, access: access, onTap: (i) => setState(() => _currentIndex = i)),
                _NavItem(icon: Icons.restaurant_menu_outlined, activeIcon: Icons.restaurant_menu, label: 'Menú', index: 1, current: _currentIndex, access: access, onTap: (i) => setState(() => _currentIndex = i)),
                // Botón carrito central
                GestureDetector(
                  onTap: () {},
                  child: Stack(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: access.primaryColor,
                          shape: BoxShape.circle,
                          boxShadow: [if (!access.highContrast) BoxShadow(color: access.primaryColor.withAlpha(80), blurRadius: 12, offset: const Offset(0, 4))],
                        ),
                        child: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 26),
                      ),
                      if (cart.totalItems > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            width: 18, height: 18,
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: Center(
                              child: Text('${cart.totalItems}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                _NavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications, label: 'Avisos', index: 2, current: _currentIndex, access: access, onTap: (i) => setState(() => _currentIndex = i)),
                _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Perfil', index: 3, current: _currentIndex, access: access, onTap: (i) => setState(() => _currentIndex = i)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int current;
  final AccessibilityProvider access;
  final ValueChanged<int> onTap;

  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.index, required this.current, required this.access, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isActive = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? access.primaryColor.withAlpha(20) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isActive ? activeIcon : icon, color: isActive ? access.primaryColor : access.secondaryTextColor, size: 24),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10 * access.textScaleFactor, color: isActive ? access.primaryColor : access.secondaryTextColor, fontWeight: isActive ? FontWeight.w700 : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/accessibility_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/settings/accessibility_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Datos de usuario simulados
  String _name = 'Carlos López';
  final String _email = 'carlos@tese.edu.mx';
  bool _isEditing = false;
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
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
          'Mi perfil',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20 * access.textScaleFactor),
        ),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit_outlined),
            onPressed: () {
              if (_isEditing) {
                setState(() {
                  _name = _nameController.text.trim().isEmpty ? _name : _nameController.text.trim();
                  _isEditing = false;
                });
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Avatar
            _buildAvatar(access),
            const SizedBox(height: 28),

            // Datos del usuario
            _buildUserCard(access),
            const SizedBox(height: 20),

            // Opciones
            _buildOptions(context, access),
            const SizedBox(height: 20),

            // Cerrar sesión
            _buildLogout(context, access),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(AccessibilityProvider access) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: access.primaryColor,
            shape: BoxShape.circle,
            boxShadow: [
              if (!access.highContrast)
                BoxShadow(
                  color: access.primaryColor.withAlpha(80),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
            ],
          ),
          child: Center(
            child: Text(
              _name.isNotEmpty ? _name[0].toUpperCase() : '?',
              style: TextStyle(
                fontSize: 42 * access.textScaleFactor,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: access.primaryColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.camera_alt_outlined, size: 15, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(AccessibilityProvider access) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: access.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: access.highContrast ? Border.all(color: Colors.white24) : null,
        boxShadow: [
          if (!access.highContrast)
            BoxShadow(color: Colors.black.withAlpha(12), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        children: [
          // Nombre
          Row(
            children: [
              Icon(Icons.person_outline, size: 20, color: access.primaryColor),
              const SizedBox(width: 10),
              Expanded(
                child: _isEditing
                    ? TextField(
                        controller: _nameController,
                        style: TextStyle(fontSize: 15 * access.textScaleFactor, color: access.textColor),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: access.primaryColor, width: 2),
                          ),
                        ),
                      )
                    : Text(
                        _name,
                        style: TextStyle(fontSize: 15 * access.textScaleFactor, fontWeight: FontWeight.w600, color: access.textColor),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: access.highContrast ? Colors.white12 : Colors.grey.shade200),
          const SizedBox(height: 12),
          // Correo
          Row(
            children: [
              Icon(Icons.email_outlined, size: 20, color: access.primaryColor),
              const SizedBox(width: 10),
              Text(
                _email,
                style: TextStyle(fontSize: 14 * access.textScaleFactor, color: access.secondaryTextColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: access.highContrast ? Colors.white12 : Colors.grey.shade200),
          const SizedBox(height: 12),
          // Rol
          Row(
            children: [
              Icon(Icons.badge_outlined, size: 20, color: access.primaryColor),
              const SizedBox(width: 10),
              Text(
                'Estudiante TESE',
                style: TextStyle(fontSize: 14 * access.textScaleFactor, color: access.secondaryTextColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptions(BuildContext context, AccessibilityProvider access) {
    final options = [
      _ProfileOption(
        icon: Icons.accessibility_new,
        label: 'Accesibilidad',
        subtitle: 'Contraste, texto, vibración',
        color: const Color(0xFF1565C0),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AccessibilityScreen()),
        ),
      ),
      _ProfileOption(
        icon: Icons.notifications_outlined,
        label: 'Notificaciones',
        subtitle: 'Gestionar avisos',
        color: const Color(0xFFE65100),
        onTap: () {},
      ),
      _ProfileOption(
        icon: Icons.lock_outline,
        label: 'Cambiar contraseña',
        subtitle: 'Actualizar tu contraseña',
        color: const Color(0xFF6A1E55),
        onTap: () {},
      ),
    ];

    return Column(
      children: options.map((o) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _OptionTile(option: o, access: access),
      )).toList(),
    );
  }

  Widget _buildLogout(BuildContext context, AccessibilityProvider access) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          side: BorderSide(color: Colors.red.shade400),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: access.cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('¿Cerrar sesión?', style: TextStyle(color: access.textColor, fontWeight: FontWeight.bold)),
              content: Text('Se cerrará tu sesión actual.', style: TextStyle(color: access.secondaryTextColor)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('Cancelar', style: TextStyle(color: access.secondaryTextColor)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  child: const Text('Cerrar sesión', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        },
        icon: Icon(Icons.logout, color: Colors.red.shade400),
        label: Text(
          'Cerrar sesión',
          style: TextStyle(fontSize: 15 * access.textScaleFactor, color: Colors.red.shade400, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ProfileOption {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _ProfileOption({required this.icon, required this.label, required this.subtitle, required this.color, required this.onTap});
}

class _OptionTile extends StatelessWidget {
  final _ProfileOption option;
  final AccessibilityProvider access;
  const _OptionTile({required this.option, required this.access});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: option.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: access.cardColor,
            borderRadius: BorderRadius.circular(14),
            border: access.highContrast ? Border.all(color: Colors.white24) : null,
            boxShadow: [if (!access.highContrast) BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: option.color.withAlpha(25), shape: BoxShape.circle),
                child: Icon(option.icon, color: option.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.label, style: TextStyle(fontSize: 14 * access.textScaleFactor, fontWeight: FontWeight.w600, color: access.textColor)),
                    Text(option.subtitle, style: TextStyle(fontSize: 12 * access.textScaleFactor, color: access.secondaryTextColor)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 14, color: access.secondaryTextColor),
            ],
          ),
        ),
      ),
    );
  }
}

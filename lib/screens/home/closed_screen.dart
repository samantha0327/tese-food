import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/accessibility_provider.dart';

class ClosedScreen extends StatelessWidget {
  const ClosedScreen({super.key});

  static const String openTime = '7:00 a.m.';
  static const String closeTime = '3:00 p.m.';

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessibilityProvider>();

    return Scaffold(
      backgroundColor: access.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo TESE
                _buildLogo(access),

                const SizedBox(height: 40),

                // Ícono de reloj con animación
                _buildClockIcon(access),

                const SizedBox(height: 28),

                // Mensaje principal
                Text(
                  'La cafetería está cerrada',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24 * access.textScaleFactor,
                    fontWeight: FontWeight.w800,
                    color: access.textColor,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Actualmente no hay servicio.\nVuelve en el siguiente horario:',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15 * access.textScaleFactor,
                    color: access.secondaryTextColor,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                // Horario de atención
                _buildScheduleCard(access),

                const SizedBox(height: 40),

                // Botón para notificarse
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: access.primaryColor,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Te avisaremos cuando abramos 🔔',
                            style: TextStyle(
                              fontSize: 14 * access.textScaleFactor,
                            ),
                          ),
                          backgroundColor: access.primaryColor,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_outlined,
                        color: Colors.white),
                    label: Text(
                      'Avisarme cuando abra',
                      style: TextStyle(
                        fontSize: 15 * access.textScaleFactor,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Botón volver
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      side: BorderSide(color: access.primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Volver',
                      style: TextStyle(
                        fontSize: 15 * access.textScaleFactor,
                        fontWeight: FontWeight.w600,
                        color: access.primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(AccessibilityProvider access) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: access.primaryColor,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.coffee, color: Colors.white, size: 26),
        ),
        const SizedBox(width: 12),
        Text(
          'TESE',
          style: TextStyle(
            fontSize: 28 * access.textScaleFactor,
            fontWeight: FontWeight.w900,
            color: access.primaryColor,
            letterSpacing: 4,
          ),
        ),
      ],
    );
  }

  Widget _buildClockIcon(AccessibilityProvider access) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: access.highContrast
            ? const Color(0xFF1A1A1A)
            : const Color(0xFFFFF3E0),
        shape: BoxShape.circle,
        border: Border.all(
          color: access.highContrast
              ? const Color(0xFFFFB74D)
              : const Color(0xFFE65100),
          width: 3,
        ),
      ),
      child: Icon(
        Icons.access_time_outlined,
        size: 64,
        color: access.highContrast
            ? const Color(0xFFFFB74D)
            : const Color(0xFFE65100),
      ),
    );
  }

  Widget _buildScheduleCard(AccessibilityProvider access) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 28),
      decoration: BoxDecoration(
        color: access.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: access.highContrast
              ? Colors.white24
              : access.primaryColor.withAlpha(80),
          width: 2,
        ),
        boxShadow: [
          if (!access.highContrast)
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.schedule_outlined,
            size: 32,
            color: access.primaryColor,
          ),
          const SizedBox(height: 10),
          Text(
            '$openTime - $closeTime',
            style: TextStyle(
              fontSize: 26 * access.textScaleFactor,
              fontWeight: FontWeight.w900,
              color: access.primaryColor,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Lunes a viernes',
            style: TextStyle(
              fontSize: 13 * access.textScaleFactor,
              color: access.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

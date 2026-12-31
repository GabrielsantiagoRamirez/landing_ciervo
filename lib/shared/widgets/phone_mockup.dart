import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Muestra una captura de la app de forma limpia, sin marco de teléfono.
///
/// Las capturas ya incluyen el chasis del dispositivo, así que aquí solo se
/// presenta la imagen (`BoxFit.contain`, sin bordes ni recuadros) adaptando el
/// ancho al espacio disponible para no provocar overflow. Si no hay imagen, se
/// muestra un placeholder.
class PhoneMockup extends StatelessWidget {
  const PhoneMockup({
    super.key,
    this.imagePath,
    this.label = 'Ciervo Club',
    this.glow = false,
    this.maxWidth = 280,
  });

  final String? imagePath;
  final String label;

  /// Mantenido por compatibilidad; ya no dibuja marco ni halo.
  final bool glow;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : maxWidth;
        final width = available < maxWidth ? available : maxWidth;

        return Center(
          child: SizedBox(
            width: width,
            child: imagePath != null
                ? Image.asset(
                    imagePath!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        _placeholder(context),
                  )
                : _placeholder(context),
          ),
        );
      },
    );
  }

  Widget _placeholder(BuildContext context) {
    return AspectRatio(
      aspectRatio: 9 / 18,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.carbonBlack,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.smartphone,
              size: 64,
              color: AppColors.gold.withValues(alpha: 0.4),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.caption(context).copyWith(
                color: AppColors.textDisabled,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Mockup placeholder',
              textAlign: TextAlign.center,
              style: AppTypography.caption(context).copyWith(
                fontSize: 11,
                color: AppColors.textDisabled.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

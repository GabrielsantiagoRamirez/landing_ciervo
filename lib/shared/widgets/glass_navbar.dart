import 'package:flutter/material.dart';
import 'dart:ui';

import '../../core/constants/content_constants.dart';
import '../../core/services/analytics_service.dart';
import '../../core/services/landing_actions.dart';
import '../../core/theme/app_breakpoints.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../buttons/secondary_button.dart';
import 'ciervo_logo.dart';

/// Altura de la barra superior. Se expone para posicionar el menú compacto.
const double kNavbarHeightCompact = 68;
const double kNavbarHeightDesktop = 80;

/// El navbar usa modo compacto (menú hamburguesa) hasta tablet inclusive para
/// evitar desbordes horizontales de los enlaces + CTAs.
bool isCompactNav(BuildContext context) =>
    MediaQuery.sizeOf(context).width <= AppBreakpoints.tabletMax;

double navbarHeight(BuildContext context) =>
    isCompactNav(context) ? kNavbarHeightCompact : kNavbarHeightDesktop;

class GlassNavbar extends StatelessWidget {
  const GlassNavbar({
    super.key,
    required this.onNavTap,
    required this.onRegisterCommerce,
    required this.onJoinUser,
    this.scrolled = false,
    this.menuOpen = false,
    this.onMenuToggle,
  });

  final void Function(String sectionKey) onNavTap;
  final VoidCallback onRegisterCommerce;
  final VoidCallback onJoinUser;
  final bool scrolled;
  final bool menuOpen;
  final VoidCallback? onMenuToggle;

  @override
  Widget build(BuildContext context) {
    final compact = isCompactNav(context);

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: navbarHeight(context),
          decoration: BoxDecoration(
            color: scrolled
                ? AppColors.glassBackground
                : AppColors.primaryBlack.withValues(alpha: 0.7),
            border: const Border(
              bottom: BorderSide(color: AppColors.divider, width: 0.5),
            ),
            boxShadow: scrolled ? AppShadows.navbar : null,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.sm : AppSpacing.xxl,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CiervoLogo(
                  size: CiervoLogoSize.compact,
                  onTap: () => onNavTap('hero'),
                  tooltip: 'Ir al inicio',
                ),
                const Spacer(),
                if (!compact) ...[
                  ...ContentConstants.navItems.map(
                    (item) => _NavLink(
                      label: item.label,
                      onTap: () => onNavTap(item.sectionKey),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SecondaryButton(
                    label: ContentConstants.ctaJoinUser,
                    onPressed: onJoinUser,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SecondaryButton(
                    label: ContentConstants.ctaRegisterCommerce,
                    onPressed: onRegisterCommerce,
                  ),
                ] else
                  IconButton(
                    iconSize: 26,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    icon: Icon(
                      menuOpen ? Icons.close : Icons.menu,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: onMenuToggle,
                    tooltip: menuOpen ? 'Cerrar menú' : 'Abrir menú',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: TextButton(
          onPressed: widget.onTap,
          style: TextButton.styleFrom(
            foregroundColor:
                _hovered ? AppColors.gold : AppColors.textSecondary,
          ),
          child: Text(widget.label, style: AppTypography.bodySmall(context)),
        ),
      ),
    );
  }
}

/// Menú compacto desplegable (móvil y tablet). Overlay a pantalla completa
/// debajo de la barra: al tocar el fondo o un enlace se cierra. El bloqueo del
/// scroll del cuerpo se gestiona desde la página.
class MobileNavMenu extends StatelessWidget {
  const MobileNavMenu({
    super.key,
    required this.onNavTap,
    required this.onRegisterCommerce,
    required this.onJoinUser,
    required this.onClose,
  });

  final void Function(String sectionKey) onNavTap;
  final VoidCallback onRegisterCommerce;
  final VoidCallback onJoinUser;
  final VoidCallback onClose;

  void _select(String sectionKey) {
    onClose();
    onNavTap(sectionKey);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height -
                kNavbarHeightCompact -
                MediaQuery.paddingOf(context).top,
          ),
          decoration: const BoxDecoration(
            color: AppColors.carbonBlack,
            border: Border(
              bottom: BorderSide(color: AppColors.divider, width: 0.5),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...ContentConstants.navItems.map(
                  (item) => _MobileNavItem(
                    label: item.label,
                    onTap: () => _select(item.sectionKey),
                  ),
                ),
                const Divider(color: AppColors.divider, height: AppSpacing.lg),
                _MobileNavItem(
                  label: ContentConstants.panelComerciosLabel,
                  highlighted: true,
                  onTap: () {
                    onClose();
                    Analytics.logEvent(Analytics.commercePanelClicked);
                    LandingActions.openBusinessPanel(context);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                  label: ContentConstants.ctaJoinUser,
                  onPressed: () {
                    onClose();
                    onJoinUser();
                  },
                  isExpanded: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(
                  label: ContentConstants.ctaRegisterCommerce,
                  onPressed: () {
                    onClose();
                    onRegisterCommerce();
                  },
                  isExpanded: true,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: onClose,
            behavior: HitTestBehavior.opaque,
            child: Container(
              color: AppColors.primaryBlack.withValues(alpha: 0.6),
            ),
          ),
        ),
      ],
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  const _MobileNavItem({
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        child: Text(
          label,
          style: AppTypography.subtitle(context).copyWith(
            fontSize: 18,
            color: highlighted ? AppColors.gold : AppColors.textPrimary,
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/constants/content_constants.dart';
import '../../../core/services/landing_actions.dart';
import '../../../core/theme/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/buttons/primary_button.dart';
import '../../../shared/buttons/secondary_button.dart';
import '../../../shared/layout/animated_section.dart';
import '../../../shared/layout/hero_background.dart';
import '../../../shared/layout/responsive_container.dart';
import '../../../shared/widgets/phone_mockup.dart';
import '../../../shared/widgets/typewriter_digitize_text.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({
    super.key,
    required this.onStartTrial,
    required this.onExploreDemo,
  });

  /// CTA principal: prueba gratuita / registro de comercio.
  final VoidCallback onStartTrial;

  /// CTA secundaria: demo del panel o de la app.
  final VoidCallback onExploreDemo;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  bool _titleDone = false;
  bool _subtitleDone = false;

  bool get _actionsVisible => _titleDone && _subtitleDone;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);
    final isTablet = AppBreakpoints.isTablet(context);

    const mockup = PhoneMockup(
      imagePath: 'assets/images/inicio.png',
      maxWidth: 300,
    );

    return HeroBackground(
      child: ResponsiveContainer(
        verticalPadding: isMobile ? 100 : 120,
        child: isMobile || isTablet
            ? Column(
                children: [
                  _buildContent(context, isMobile, isTablet),
                  const SizedBox(height: AppSpacing.xxl),
                  AnimatedSection(
                    delay: const Duration(milliseconds: 400),
                    child: mockup,
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: _buildContent(context, isMobile, isTablet)),
                  const SizedBox(width: AppSpacing.xxxl),
                  AnimatedSection(
                    delay: const Duration(milliseconds: 500),
                    child: mockup,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isMobile, bool isTablet) {
    final align =
        isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = isMobile ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        TypewriterDigitizeText(
          text: ContentConstants.heroTitle,
          textAlign: textAlign,
          style: AppTypography.hero(
            context,
            isMobile: isMobile,
            isTablet: isTablet,
          ),
          charDuration: const Duration(milliseconds: 36),
          startDelay: const Duration(milliseconds: 180),
          onCompleted: () {
            if (!_titleDone) setState(() => _titleDone = true);
          },
        ),
        const SizedBox(height: AppSpacing.md),
        if (_titleDone)
          TypewriterDigitizeText(
            key: const ValueKey('hero-subtitle'),
            text: ContentConstants.heroSubtitle,
            textAlign: textAlign,
            style: AppTypography.body(context).copyWith(
              fontSize: isMobile ? 16 : 18,
              height: 1.5,
            ),
            charDuration: const Duration(milliseconds: 14),
            startDelay: const Duration(milliseconds: 120),
            showCursor: true,
            onCompleted: () {
              if (!_subtitleDone) setState(() => _subtitleDone = true);
            },
          )
        else
          Opacity(
            opacity: 0,
            child: Text(
              ContentConstants.heroSubtitle,
              textAlign: textAlign,
              style: AppTypography.body(context).copyWith(
                fontSize: isMobile ? 16 : 18,
                height: 1.5,
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.xl),
        AnimatedOpacity(
          opacity: _actionsVisible ? 1 : 0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
          child: AnimatedSlide(
            offset: _actionsVisible ? Offset.zero : const Offset(0, 0.12),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            child: IgnorePointer(
              ignoring: !_actionsVisible,
              child: Column(
                crossAxisAlignment: align,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    alignment:
                        isMobile ? WrapAlignment.center : WrapAlignment.start,
                    children: [
                      PrimaryButton(
                        label: ContentConstants.heroPrimaryCta,
                        onPressed: widget.onStartTrial,
                      ),
                      SecondaryButton(
                        label: ContentConstants.heroSecondaryCta,
                        onPressed: widget.onExploreDemo,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _MerchantLoginLink(centered: isMobile),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MerchantLoginLink extends StatefulWidget {
  const _MerchantLoginLink({required this.centered});

  final bool centered;

  @override
  State<_MerchantLoginLink> createState() => _MerchantLoginLinkState();
}

class _MerchantLoginLinkState extends State<_MerchantLoginLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: widget.centered ? Alignment.center : Alignment.centerLeft,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => LandingActions.openBusinessPanel(context),
          child: Text(
            ContentConstants.merchantLoginCta,
            textAlign: widget.centered ? TextAlign.center : TextAlign.start,
            style: AppTypography.bodySmall(context).copyWith(
              fontSize: 14,
              color: _hovered ? AppColors.gold : AppColors.textSecondary,
              decoration: TextDecoration.underline,
              decorationColor:
                  _hovered ? AppColors.gold : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

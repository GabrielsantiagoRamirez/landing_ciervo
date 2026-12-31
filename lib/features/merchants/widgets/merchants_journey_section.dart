import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/content_constants.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/landing_actions.dart';
import '../../../core/theme/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/buttons/primary_button.dart';
import '../../../shared/buttons/secondary_button.dart';
import '../../../shared/layout/animated_section.dart';
import '../../../shared/layout/responsive_container.dart';
import '../../../shared/layout/responsive_grid.dart';
import '../../../shared/widgets/phone_mockup.dart';
import '../../../shared/widgets/section_title.dart';

/// Recorrido de conversión para comercios:
/// beneficios → horario → demo → prueba 90 días.
class MerchantsJourneySection extends StatelessWidget {
  const MerchantsJourneySection({
    super.key,
    required this.onStartTrial,
    required this.onTryApp,
  });

  final VoidCallback onStartTrial;
  final VoidCallback onTryApp;

  static const _benefitIcons = <IconData>[
    Icons.travel_explore_outlined,
    Icons.dashboard_customize_outlined,
    Icons.visibility_outlined,
    Icons.favorite_border,
    Icons.bolt_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.carbonBlack,
      child: Column(
        children: [
          ResponsiveContainer(
            child: AnimatedSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionEyebrow(text: ContentConstants.merchantsEyebrow),
                  const SizedBox(height: AppSpacing.md),
                  SectionTitle(
                    title: ContentConstants.merchantsTitle,
                    alignment: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SectionSubtitle(
                    subtitle: ContentConstants.merchantsDescription,
                    alignment: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 3,
                    largeDesktopColumns: 3,
                    minItemWidth: 300,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      for (var i = 0;
                          i < ContentConstants.merchantBenefits.length;
                          i++)
                        _BenefitCard(
                          icon: _benefitIcons[i % _benefitIcons.length],
                          benefit: ContentConstants.merchantBenefits[i],
                          delayIndex: i,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const _ScheduleBlock(),
          _DemoBlock(onTryApp: onTryApp),
          _TrialBlock(onStartTrial: onStartTrial),
        ],
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  const _BenefitCard({
    required this.icon,
    required this.benefit,
    required this.delayIndex,
  });

  final IconData icon;
  final MerchantBenefit benefit;
  final int delayIndex;

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: Duration(milliseconds: 80 * delayIndex),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.primaryBlack,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.gold, size: 26),
            ),
            if (benefit.eyebrow != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                benefit.eyebrow!.toUpperCase(),
                style: AppTypography.caption(context).copyWith(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            Text(
              benefit.title,
              style: AppTypography.subtitle(context).copyWith(fontSize: 22),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              benefit.description,
              style: AppTypography.bodySmall(context).copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleBlock extends StatelessWidget {
  const _ScheduleBlock();

  @override
  Widget build(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);
    return ResponsiveContainer(
      child: AnimatedSection(
        delay: const Duration(milliseconds: 120),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? AppSpacing.lg : AppSpacing.xxl),
          decoration: BoxDecoration(
            color: AppColors.primaryBlack,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionEyebrow(text: ContentConstants.scheduleEyebrow),
              const SizedBox(height: AppSpacing.md),
              Text(
                ContentConstants.scheduleTitle,
                style: AppTypography.sectionTitle(context).copyWith(
                  fontSize: isMobile ? 26 : 32,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                ContentConstants.scheduleDescription,
                style: AppTypography.bodySmall(context).copyWith(height: 1.5),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final mode in ContentConstants.scheduleModes)
                    _ScheduleChip(label: mode),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleChip extends StatelessWidget {
  const _ScheduleChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, color: AppColors.gold, size: 18),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.bodySmall(context).copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoBlock extends StatelessWidget {
  const _DemoBlock({required this.onTryApp});

  final VoidCallback onTryApp;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    return ResponsiveContainer(
      child: AnimatedSection(
        delay: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? AppSpacing.lg : AppSpacing.xxl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.divider),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.gold.withValues(alpha: 0.08),
                AppColors.primaryBlack,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionEyebrow(text: ContentConstants.demoEyebrow),
              const SizedBox(height: AppSpacing.md),
              Text(
                ContentConstants.demoTitle,
                style:
                    AppTypography.sectionTitle(context).copyWith(fontSize: 28),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                ContentConstants.demoDescription,
                style: AppTypography.bodySmall(context).copyWith(height: 1.5),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                ContentConstants.demoCredentialsNote,
                style: AppTypography.caption(context).copyWith(
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Panel administrativo',
                style: AppTypography.subtitle(context).copyWith(fontSize: 18),
              ),
              const SizedBox(height: AppSpacing.sm),
              ResponsiveGrid(
                mobileColumns: 1,
                tabletColumns: 2,
                desktopColumns: 2,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (final account in ContentConstants.demoPanelAccounts)
                    _CredentialCard(account: account),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: Alignment.centerLeft,
                child: PrimaryButton(
                  label: ContentConstants.demoPanelCta,
                  onPressed: () {
                    Analytics.logEvent(Analytics.commercePanelClicked);
                    LandingActions.openBusinessPanel(context);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Aplicación móvil',
                style: AppTypography.subtitle(context).copyWith(fontSize: 18),
              ),
              const SizedBox(height: AppSpacing.sm),
              ResponsiveGrid(
                mobileColumns: 1,
                tabletColumns: 2,
                desktopColumns: 2,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (final account in ContentConstants.demoMobileAccounts)
                    _CredentialCard(account: account),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: Alignment.centerLeft,
                child: SecondaryButton(
                  label: ContentConstants.demoAppCta,
                  onPressed: () {
                    Analytics.logEvent(Analytics.appDownloadClicked);
                    onTryApp();
                  },
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(height: AppSpacing.xxl),
                const Center(
                  child: PhoneMockup(
                    imagePath: 'assets/images/seleccionar.png',
                    maxWidth: 220,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CredentialCard extends StatelessWidget {
  const _CredentialCard({required this.account});

  final DemoCredential account;

  Future<void> _copy(BuildContext context, String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copiado'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.carbonBlack,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryBlack,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  account.title,
                  style: AppTypography.subtitle(context).copyWith(fontSize: 16),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  account.country,
                  style: AppTypography.caption(context).copyWith(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            account.subtitle,
            style: AppTypography.caption(context),
          ),
          const SizedBox(height: AppSpacing.md),
          _CredentialRow(
            label: 'Email',
            value: account.email,
            onCopy: () => _copy(context, 'Email', account.email),
          ),
          const SizedBox(height: AppSpacing.xs),
          _CredentialRow(
            label: 'Password',
            value: account.password,
            onCopy: () => _copy(context, 'Password', account.password),
          ),
          if (account.note != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              account.note!,
              style: AppTypography.caption(context).copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CredentialRow extends StatelessWidget {
  const _CredentialRow({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: AppTypography.caption(context).copyWith(
              color: AppColors.gold,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
            style: AppTypography.bodySmall(context).copyWith(
              fontFamily: 'monospace',
              fontSize: 13,
            ),
          ),
        ),
        IconButton(
          onPressed: onCopy,
          tooltip: 'Copiar $label',
          icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.gold),
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}

class _TrialBlock extends StatelessWidget {
  const _TrialBlock({required this.onStartTrial});

  final VoidCallback onStartTrial;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    return ResponsiveContainer(
      child: AnimatedSection(
        delay: const Duration(milliseconds: 80),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? AppSpacing.lg : AppSpacing.xxl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.gold.withValues(alpha: 0.16),
                AppColors.primaryBlack,
              ],
            ),
          ),
          child: Column(
            children: [
              SectionEyebrow(text: ContentConstants.trialEyebrow),
              const SizedBox(height: AppSpacing.md),
              Text(
                ContentConstants.trialTitle,
                textAlign: TextAlign.center,
                style: AppTypography.sectionTitle(context).copyWith(
                  fontSize: isMobile ? 28 : 36,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                ContentConstants.trialSubtitle,
                textAlign: TextAlign.center,
                style: AppTypography.subtitle(context).copyWith(
                  color: AppColors.gold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Text(
                  ContentConstants.trialDescription,
                  textAlign: TextAlign.center,
                  style:
                      AppTypography.bodySmall(context).copyWith(height: 1.5),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: ContentConstants.trialCta,
                onPressed: onStartTrial,
                isExpanded: isMobile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

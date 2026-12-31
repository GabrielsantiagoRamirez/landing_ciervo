import 'package:flutter/material.dart';

import '../../../core/constants/content_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/cards/feature_card.dart';
import '../../../shared/layout/animated_section.dart';
import '../../../shared/layout/responsive_container.dart';
import '../../../shared/layout/responsive_grid.dart';
import '../../../shared/widgets/section_title.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      child: AnimatedSection(
        child: ResponsiveGrid(
          mobileColumns: 2,
          tabletColumns: 4,
          desktopColumns: 4,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: ContentConstants.stats
              .map((stat) => _StatCard(stat: stat))
              .toList(),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final StatItem stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stat.isText)
            const Icon(Icons.verified_outlined, color: AppColors.gold, size: 36)
          else
            Text(
              '${stat.prefix}${stat.value}',
              textAlign: TextAlign.center,
              style: AppTypography.sectionTitle(context).copyWith(
                color: AppColors.gold,
                fontSize: 36,
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            stat.label,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall(context),
          ),
        ],
      ),
    );
  }
}

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      child: AnimatedSection(
        child: Column(
          children: [
            SectionTitle(
              title: ContentConstants.aboutTitle,
              alignment: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              ContentConstants.aboutDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class FeaturesGridSection extends StatelessWidget {
  const FeaturesGridSection({
    super.key,
    required this.onLearnMore,
  });

  final void Function(String sectionKey) onLearnMore;

  @override
  Widget build(BuildContext context) {
    final features = [
      (Icons.account_balance_wallet_outlined, ContentConstants.walletTitle,
          ContentConstants.walletDescription, 'wallet'),
      (Icons.delivery_dining_outlined, ContentConstants.deliveryTitle,
          ContentConstants.deliveryDescription, 'delivery'),
      (Icons.event_outlined, ContentConstants.eventsTitle,
          ContentConstants.eventsDescription, 'events'),
      (Icons.calendar_month_outlined, ContentConstants.reservationsTitle,
          ContentConstants.reservationsDescription, 'reservations'),
      (Icons.local_offer_outlined, ContentConstants.promotionsTitle,
          ContentConstants.promotionsDescription, 'promotions'),
      (Icons.family_restroom_outlined, ContentConstants.familyTitle,
          ContentConstants.familyDescription, 'family'),
      (Icons.child_care_outlined, ContentConstants.kidsTitle,
          ContentConstants.kidsDescription, 'kids'),
      (Icons.storefront_outlined, ContentConstants.businessTitle,
          ContentConstants.businessDescription, 'business'),
    ];

    return ResponsiveContainer(
      child: AnimatedSection(
        child: Column(
          children: [
            SectionTitle(
              title: ContentConstants.featuresSectionTitle,
              alignment: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            SectionSubtitle(
              subtitle: ContentConstants.featuresSectionSubtitle,
              alignment: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            ResponsiveGrid(
              mobileColumns: 1,
              tabletColumns: 2,
              desktopColumns: 3,
              largeDesktopColumns: 4,
              minItemWidth: 260,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final f in features)
                  FeatureCard(
                    icon: f.$1,
                    title: f.$2,
                    description: f.$3,
                    onLearnMore: () => onLearnMore(f.$4),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

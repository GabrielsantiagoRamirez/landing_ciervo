import 'package:flutter/material.dart';

import '../../../core/constants/content_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/buttons/download_badge.dart';
import '../../../shared/cards/membership_card.dart';
import '../../../shared/layout/animated_section.dart';
import '../../../shared/layout/responsive_container.dart';
import '../../../shared/layout/responsive_grid.dart';
import '../../../shared/widgets/section_title.dart';

class MembershipsSection extends StatelessWidget {
  const MembershipsSection({
    super.key,
    required this.onPlanSelected,
  });

  final void Function(MembershipItem plan) onPlanSelected;

  @override
  Widget build(BuildContext context) {
    final plans = ContentConstants.memberships;

    return SizedBox(
      width: double.infinity,
      child: ResponsiveContainer(
        child: AnimatedSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                title: ContentConstants.membershipsTitle,
                alignment: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              SectionSubtitle(
                subtitle: ContentConstants.membershipsSubtitle,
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
                  for (final plan in plans)
                    MembershipCard(
                      name: plan.name,
                      description: plan.description,
                      benefits: plan.benefits,
                      highlighted: plan.name == 'GOLD',
                      onLearnMore: () => onPlanSelected(plan),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DownloadSection extends StatelessWidget {
  const DownloadSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ResponsiveContainer(
        child: AnimatedSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                title: ContentConstants.downloadTitle,
                alignment: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              SectionSubtitle(
                subtitle: ContentConstants.downloadMembershipCta,
                alignment: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                alignment: WrapAlignment.center,
                children: const [
                  DownloadBadge(store: DownloadStore.googlePlay),
                  DownloadBadge(store: DownloadStore.appStore),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/registration_constants.dart';
import '../../../core/constants/url_constants.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/registration_service.dart';
import '../../../core/theme/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/buttons/download_badge.dart';
import '../../../shared/buttons/primary_button.dart';
import '../../../shared/layout/responsive_container.dart';
import '../../../shared/forms/ciervo_form_fields.dart';
import '../../../shared/widgets/section_title.dart';
import 'registration_form_parts.dart';
import 'registration_validators.dart';

class UserRegistrationSection extends StatefulWidget {
  const UserRegistrationSection({super.key});

  @override
  State<UserRegistrationSection> createState() =>
      _UserRegistrationSectionState();
}

class _UserRegistrationSectionState extends State<UserRegistrationSection> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _honeypot = TextEditingController();

  String? _country;
  final Set<String> _interests = {};
  bool _consent = false;
  bool _marketing = false;

  bool _interestsError = false;
  bool _consentError = false;

  bool _submitting = false;
  bool _submitted = false;
  bool _started = false;
  String? _errorMessage;
  late final DateTime _openedAt;

  @override
  void initState() {
    super.initState();
    _openedAt = DateTime.now();
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _city, _honeypot]) {
      c.dispose();
    }
    super.dispose();
  }

  void _markStarted() {
    if (!_started) {
      _started = true;
      Analytics.logEvent(Analytics.userFormStarted);
    }
  }

  void _toggleInterest(String value) {
    _markStarted();
    setState(() {
      if (_interests.contains(value)) {
        _interests.remove(value);
      } else {
        _interests.add(value);
      }
      if (_interests.isNotEmpty) _interestsError = false;
    });
  }

  Future<void> _submit() async {
    if (_submitting || _submitted) return;

    final formValid = _formKey.currentState?.validate() ?? false;
    final interestsValid = _interests.isNotEmpty;
    final consentValid = _consent;

    setState(() {
      _interestsError = !interestsValid;
      _consentError = !consentValid;
    });

    if (!formValid || !interestsValid || !consentValid) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    Analytics.logEvent(Analytics.userFormSubmitted);

    final payload = <String, dynamic>{
      'formType': 'user',
      'name': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'country': _country ?? '',
      'city': _city.text.trim(),
      'interests': _interests.toList(),
      'marketingConsent': _marketing,
      'company': _honeypot.text, // honeypot
      'elapsedMs': DateTime.now().difference(_openedAt).inMilliseconds,
    };

    final result = await RegistrationService.submit(
      path: UrlConstants.registerUserPath,
      payload: payload,
    );

    if (!mounted) return;

    if (result.success) {
      setState(() {
        _submitting = false;
        _submitted = true;
      });
      Analytics.logEvent(Analytics.userFormSuccess);
    } else {
      setState(() {
        _submitting = false;
        _errorMessage = result.message;
      });
      Analytics.logEvent(Analytics.userFormError);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.carbonBlack,
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionEyebrow(text: RegistrationConstants.userFormEyebrow),
            const SizedBox(height: AppSpacing.md),
            SectionTitle(
              title: RegistrationConstants.userFormTitle,
              alignment: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            SectionSubtitle(
              subtitle: RegistrationConstants.userFormDescription,
              alignment: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            if (AppConstants.appsPublished) ...[
              _StoreButtons(),
              const SizedBox(height: AppSpacing.xxl),
            ],
            FormCard(
              maxWidth: 720,
              child:
                  _submitted ? _buildSuccess(context) : _buildForm(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    return Form(
      key: _formKey,
      onChanged: _markStarted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PreRegistrationNote(),
          const SizedBox(height: AppSpacing.lg),
          HoneypotField(controller: _honeypot),
          CiervoTextField(
            controller: _name,
            label: 'Nombre completo',
            isRequired: true,
            autofillHints: const [AutofillHints.name],
            maxLength: 120,
            validator: RegistrationValidators.required,
          ),
          const SizedBox(height: AppSpacing.md),
          CiervoTextField(
            controller: _email,
            label: 'Correo electrónico',
            isRequired: true,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            maxLength: 120,
            validator: RegistrationValidators.email,
          ),
          const SizedBox(height: AppSpacing.md),
          _pair(isMobile, [
            CiervoTextField(
              controller: _phone,
              label: 'Teléfono (opcional)',
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              maxLength: 30,
              validator: RegistrationValidators.optionalPhone,
            ),
            CiervoDropdownField(
              label: 'País',
              value: _country,
              items: RegistrationConstants.countries,
              isRequired: true,
              onChanged: (v) => setState(() => _country = v),
              validator: (v) => RegistrationValidators.selection(
                v,
                RegistrationConstants.errSelectCountry,
              ),
            ),
          ]),
          CiervoTextField(
            controller: _city,
            label: 'Ciudad',
            isRequired: true,
            autofillHints: const [AutofillHints.addressCity],
            maxLength: 80,
            validator: RegistrationValidators.required,
          ),
          const SizedBox(height: AppSpacing.lg),
          CiervoMultiSelectField(
            label: 'Intereses',
            options: RegistrationConstants.userInterests,
            selected: _interests,
            onToggle: _toggleInterest,
            errorText: _interestsError
                ? RegistrationConstants.errSelectAtLeastOne
                : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          CiervoConsentCheckbox(
            value: _consent,
            onChanged: (v) => setState(() {
              _consent = v;
              if (v) _consentError = false;
            }),
            text: RegistrationConstants.privacyConsentText,
            linkLabel: RegistrationConstants.privacyConsentLinkLabel,
            onLinkTap: () => context.go(UrlConstants.privacy),
            errorText: _consentError ? RegistrationConstants.errConsent : null,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 48, top: 4),
            child: Text(
              RegistrationConstants.privacyClarification,
              style: AppTypography.caption(context),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          CiervoConsentCheckbox(
            value: _marketing,
            onChanged: (v) => setState(() => _marketing = v),
            text: RegistrationConstants.marketingConsentText,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            FormErrorBanner(message: _errorMessage!),
          ],
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: _submitting
                ? RegistrationConstants.userSubmittingLabel
                : RegistrationConstants.userSubmitLabel,
            onPressed: _submitting ? null : _submit,
            isLoading: _submitting,
            isExpanded: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.celebration_outlined, color: AppColors.gold, size: 56),
        const SizedBox(height: AppSpacing.md),
        Text(
          RegistrationConstants.userSuccessTitle,
          textAlign: TextAlign.center,
          style: AppTypography.subtitle(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          RegistrationConstants.userSuccessMessage,
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall(context),
        ),
      ],
    );
  }

  Widget _pair(bool isMobile, List<Widget> children) {
    if (isMobile) {
      return Column(
        children: [
          for (final child in children)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: child,
            ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            Expanded(child: children[i]),
            if (i < children.length - 1) const SizedBox(width: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _PreRegistrationNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.gold, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              RegistrationConstants.userPreRegistrationNote,
              style: AppTypography.bodySmall(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      alignment: WrapAlignment.center,
      children: const [
        DownloadBadge(store: DownloadStore.googlePlay),
        DownloadBadge(store: DownloadStore.appStore),
      ],
    );
  }
}

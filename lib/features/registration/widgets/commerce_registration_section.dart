import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/registration_constants.dart';
import '../../../core/constants/url_constants.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/landing_actions.dart';
import '../../../core/services/registration_service.dart';
import '../../../core/theme/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/buttons/primary_button.dart';
import '../../../shared/buttons/secondary_button.dart';
import '../../../shared/forms/ciervo_form_fields.dart';
import '../../../shared/layout/responsive_container.dart';
import '../../../shared/widgets/section_title.dart';
import 'registration_form_parts.dart';
import 'registration_validators.dart';

class CommerceRegistrationSection extends StatefulWidget {
  const CommerceRegistrationSection({super.key, required this.onBackHome});

  final VoidCallback onBackHome;

  @override
  State<CommerceRegistrationSection> createState() =>
      _CommerceRegistrationSectionState();
}

class _CommerceRegistrationSectionState
    extends State<CommerceRegistrationSection> {
  final _formKey = GlobalKey<FormState>();

  final _establishment = TextEditingController();
  final _responsible = TextEditingController();
  final _role = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _description = TextEditingController();
  final _goal = TextEditingController();
  final _website = TextEditingController();
  final _social = TextEditingController();
  final _branches = TextEditingController();
  final _schedule = TextEditingController();
  final _comments = TextEditingController();
  final _honeypot = TextEditingController();

  String? _country;
  String? _category;
  final Set<String> _objectives = {};
  bool _consent = false;
  bool _marketing = false;

  bool _objectivesError = false;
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
    for (final c in [
      _establishment,
      _responsible,
      _role,
      _email,
      _phone,
      _city,
      _address,
      _description,
      _goal,
      _website,
      _social,
      _branches,
      _schedule,
      _comments,
      _honeypot,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _markStarted() {
    if (!_started) {
      _started = true;
      Analytics.logEvent(Analytics.commerceFormStarted);
    }
  }

  void _toggleObjective(String value) {
    _markStarted();
    setState(() {
      if (_objectives.contains(value)) {
        _objectives.remove(value);
      } else {
        _objectives.add(value);
      }
      if (_objectives.isNotEmpty) _objectivesError = false;
    });
  }

  Future<void> _submit() async {
    if (_submitting || _submitted) return;

    final formValid = _formKey.currentState?.validate() ?? false;
    final objectivesValid = _objectives.isNotEmpty;
    final consentValid = _consent;

    setState(() {
      _objectivesError = !objectivesValid;
      _consentError = !consentValid;
    });

    if (!formValid || !objectivesValid || !consentValid) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    Analytics.logEvent(Analytics.commerceFormSubmitted);

    final payload = <String, dynamic>{
      'formType': 'commerce',
      'establishment': _establishment.text.trim(),
      'responsible': _responsible.text.trim(),
      'role': _role.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'country': _country ?? '',
      'city': _city.text.trim(),
      'category': _category ?? '',
      'address': _address.text.trim(),
      'description': _description.text.trim(),
      'goal': _goal.text.trim(),
      'objectives': _objectives.toList(),
      'website': _website.text.trim(),
      'social': _social.text.trim(),
      'branches': _branches.text.trim(),
      'schedule': _schedule.text.trim(),
      'comments': _comments.text.trim(),
      'marketingConsent': _marketing,
      // Anti-spam
      'company': _honeypot.text, // honeypot: debe llegar vacío
      'elapsedMs': DateTime.now().difference(_openedAt).inMilliseconds,
    };

    final result = await RegistrationService.submit(
      path: UrlConstants.registerCommercePath,
      payload: payload,
    );

    if (!mounted) return;

    if (result.success) {
      setState(() {
        _submitting = false;
        _submitted = true;
      });
      Analytics.logEvent(Analytics.commerceFormSuccess);
    } else {
      setState(() {
        _submitting = false;
        _errorMessage = result.message;
      });
      Analytics.logEvent(Analytics.commerceFormError);
    }
  }

  void _openPanel() {
    Analytics.logEvent(Analytics.commercePanelClicked);
    LandingActions.openBusinessPanel(context);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primaryBlack,
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionEyebrow(text: RegistrationConstants.commerceFormEyebrow),
            const SizedBox(height: AppSpacing.md),
            SectionTitle(
              title: RegistrationConstants.commerceFormTitle,
              alignment: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            SectionSubtitle(
              subtitle: RegistrationConstants.commerceFormDescription,
              alignment: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            FormCard(
              child: _submitted ? _buildSuccess(context) : _buildForm(context),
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
          HoneypotField(controller: _honeypot),
          _pair(isMobile, [
            CiervoTextField(
              controller: _establishment,
              label: 'Nombre del establecimiento',
              isRequired: true,
              autofillHints: const [AutofillHints.organizationName],
              maxLength: 120,
              validator: RegistrationValidators.required,
            ),
            CiervoTextField(
              controller: _responsible,
              label: 'Nombre completo del responsable',
              isRequired: true,
              autofillHints: const [AutofillHints.name],
              maxLength: 120,
              validator: RegistrationValidators.required,
            ),
          ]),
          _pair(isMobile, [
            CiervoTextField(
              controller: _role,
              label: 'Cargo o relación con el negocio',
              isRequired: true,
              maxLength: 80,
              validator: RegistrationValidators.required,
            ),
            CiervoTextField(
              controller: _email,
              label: 'Correo electrónico',
              isRequired: true,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              maxLength: 120,
              validator: RegistrationValidators.email,
            ),
          ]),
          _pair(isMobile, [
            CiervoTextField(
              controller: _phone,
              label: 'Teléfono o WhatsApp',
              isRequired: true,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              maxLength: 30,
              validator: RegistrationValidators.phone,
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
          _pair(isMobile, [
            CiervoTextField(
              controller: _city,
              label: 'Ciudad',
              isRequired: true,
              autofillHints: const [AutofillHints.addressCity],
              maxLength: 80,
              validator: RegistrationValidators.required,
            ),
            CiervoDropdownField(
              label: 'Categoría del comercio',
              value: _category,
              items: RegistrationConstants.commerceCategories,
              isRequired: true,
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => RegistrationValidators.selection(
                v,
                RegistrationConstants.errSelectCategory,
              ),
            ),
          ]),
          _field(CiervoTextField(
            controller: _address,
            label: 'Dirección del establecimiento',
            isRequired: true,
            autofillHints: const [AutofillHints.streetAddressLine1],
            maxLength: 160,
            validator: RegistrationValidators.required,
          )),
          _field(CiervoTextField(
            controller: _description,
            label: 'Descripción breve del negocio',
            isRequired: true,
            maxLines: 3,
            maxLength: 600,
            textInputAction: TextInputAction.newline,
            validator: RegistrationValidators.required,
          )),
          _field(CiervoTextField(
            controller: _goal,
            label: '¿Qué deseas encontrar en Ciervo Club?',
            isRequired: true,
            maxLines: 2,
            maxLength: 400,
            textInputAction: TextInputAction.newline,
            validator: RegistrationValidators.required,
          )),
          const SizedBox(height: AppSpacing.md),
          CiervoMultiSelectField(
            label: 'Objetivos dentro de Ciervo Club',
            options: RegistrationConstants.commerceObjectives,
            selected: _objectives,
            onToggle: _toggleObjective,
            errorText: _objectivesError
                ? RegistrationConstants.errSelectAtLeastOne
                : null,
          ),
          const FormSectionDivider(label: 'Datos opcionales'),
          _pair(isMobile, [
            CiervoTextField(
              controller: _website,
              label: 'Sitio web (opcional)',
              keyboardType: TextInputType.url,
              autofillHints: const [AutofillHints.url],
              maxLength: 160,
            ),
            CiervoTextField(
              controller: _social,
              label: 'Instagram u otra red (opcional)',
              maxLength: 120,
            ),
          ]),
          _pair(isMobile, [
            CiervoTextField(
              controller: _branches,
              label: 'Número aproximado de sedes (opcional)',
              keyboardType: TextInputType.number,
              maxLength: 6,
            ),
            CiervoTextField(
              controller: _schedule,
              label: 'Horario de atención (opcional)',
              maxLength: 120,
            ),
          ]),
          _field(CiervoTextField(
            controller: _comments,
            label: 'Comentarios adicionales (opcional)',
            maxLines: 3,
            maxLength: 500,
            textInputAction: TextInputAction.newline,
          )),
          const SizedBox(height: AppSpacing.md),
          CiervoConsentCheckbox(
            value: _consent,
            onChanged: (v) => setState(() {
              _consent = v;
              if (v) _consentError = false;
            }),
            text: RegistrationConstants.privacyConsentText,
            linkLabel: RegistrationConstants.privacyConsentLinkLabel,
            onLinkTap: () => context.go(UrlConstants.privacy),
            errorText:
                _consentError ? RegistrationConstants.errConsent : null,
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
                ? RegistrationConstants.commerceSubmittingLabel
                : RegistrationConstants.commerceSubmitLabel,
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
        const Icon(Icons.verified_outlined, color: AppColors.gold, size: 56),
        const SizedBox(height: AppSpacing.md),
        Text(
          RegistrationConstants.commerceSuccessTitle,
          textAlign: TextAlign.center,
          style: AppTypography.subtitle(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          RegistrationConstants.commerceSuccessMessage,
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall(context),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              SecondaryButton(
                label: 'Volver al inicio',
                onPressed: widget.onBackHome,
              ),
              PrimaryButton(
                label: 'Ir al panel para comercios',
                onPressed: _openPanel,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          RegistrationConstants.commercePanelHelper,
          textAlign: TextAlign.center,
          style: AppTypography.caption(context),
        ),
      ],
    );
  }

  // Coloca uno o dos campos por fila (dos columnas en escritorio).
  Widget _pair(bool isMobile, List<Widget> children) {
    if (isMobile) {
      return Column(
        children: [
          for (final child in children) _field(child),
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

  Widget _field(Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: child,
      );
}

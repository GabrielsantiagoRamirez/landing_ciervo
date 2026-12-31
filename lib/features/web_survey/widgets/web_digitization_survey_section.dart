import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/web_survey_constants.dart';
import '../../../core/services/landing_actions.dart';
import '../../../core/theme/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/buttons/primary_button.dart';
import '../../../shared/buttons/secondary_button.dart';
import '../../../shared/forms/ciervo_form_fields.dart';
import '../../../shared/layout/animated_section.dart';
import '../../../shared/layout/responsive_container.dart';
import '../../../shared/widgets/section_title.dart';
import '../../registration/widgets/registration_form_parts.dart';
import '../../registration/widgets/registration_validators.dart';

/// Encuesta para empresas que quieren digitalizarse y desarrollar su página web.
///
/// Al finalizar, el usuario elige enviar por WhatsApp o correo con el resumen
/// de todas las respuestas.
class WebDigitizationSurveySection extends StatefulWidget {
  const WebDigitizationSurveySection({super.key});

  @override
  State<WebDigitizationSurveySection> createState() =>
      _WebDigitizationSurveySectionState();
}

class _WebDigitizationSurveySectionState
    extends State<WebDigitizationSurveySection> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _company = TextEditingController();
  final _activity = TextEditingController();
  final _socialLinks = TextEditingController();
  final _comments = TextEditingController();

  String? _country;
  String? _digitizeIntent;
  String? _hasWebsite;
  String? _hasSocial;
  String? _clarity;
  String? _assets;
  String? _budgetPlanned;
  String? _budgetRange;
  final Set<String> _needs = {};

  bool _needsError = false;
  bool _showChannelStep = false;
  bool _sending = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _email,
      _phone,
      _city,
      _company,
      _activity,
      _socialLinks,
      _comments,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _wantsBudgetAmount =>
      _budgetPlanned == WebSurveyConstants.budgetPlanned.first;

  void _toggleNeed(String value) {
    setState(() {
      if (_needs.contains(value)) {
        _needs.remove(value);
      } else {
        _needs.add(value);
      }
      if (_needs.isNotEmpty) _needsError = false;
    });
  }

  bool _validateExtras() {
    var ok = true;
    if (_needs.isEmpty) {
      _needsError = true;
      ok = false;
    }
    if (_wantsBudgetAmount &&
        (_budgetRange == null || _budgetRange!.isEmpty)) {
      ok = false;
    }
    setState(() {});
    return ok;
  }

  void _goToChannelStep() {
    final formOk = _formKey.currentState?.validate() ?? false;
    final extrasOk = _validateExtras();
    if (!formOk || !extrasOk) return;
    setState(() => _showChannelStep = true);
  }

  String _buildMessageBody() {
    final buffer = StringBuffer()
      ..writeln('Hola Ciervo Club,')
      ..writeln()
      ..writeln('Solicitud de digitalización / página web:')
      ..writeln()
      ..writeln('Nombre: ${_name.text.trim()}')
      ..writeln('Correo: ${_email.text.trim()}')
      ..writeln('Teléfono: ${_phone.text.trim()}')
      ..writeln('País: ${_country ?? ''}')
      ..writeln('Ciudad: ${_city.text.trim()}')
      ..writeln('Empresa: ${_company.text.trim()}')
      ..writeln('Actividad: ${_activity.text.trim()}')
      ..writeln()
      ..writeln('¿Quiere digitalizarse?: ${_digitizeIntent ?? ''}')
      ..writeln('Sitio web actual: ${_hasWebsite ?? ''}')
      ..writeln('Redes sociales: ${_hasSocial ?? ''}');
    if (_socialLinks.text.trim().isNotEmpty) {
      buffer.writeln('Enlaces de redes: ${_socialLinks.text.trim()}');
    }
    buffer
      ..writeln('Claridad del proyecto: ${_clarity ?? ''}')
      ..writeln('Materiales listos: ${_assets ?? ''}')
      ..writeln('Necesidades: ${_needs.join(', ')}')
      ..writeln('¿Tiene presupuesto?: ${_budgetPlanned ?? ''}');
    if (_wantsBudgetAmount) {
      buffer.writeln('Inversión pensada: ${_budgetRange ?? ''}');
    }
    if (_comments.text.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Comentarios:')
        ..writeln(_comments.text.trim());
    }
    buffer
      ..writeln()
      ..writeln('— Enviado desde la landing de ${AppConstants.siteUrl}');
    return buffer.toString();
  }

  Future<void> _sendWhatsapp() async {
    if (_sending) return;
    setState(() => _sending = true);
    final ok = await LandingActions.openWhatsappWithMessage(
      context,
      message: _buildMessageBody(),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      LandingActions.showSnackBar(
        context,
        'Se abrió WhatsApp con tu solicitud.',
      );
    }
  }

  Future<void> _sendEmail() async {
    if (_sending) return;
    setState(() => _sending = true);
    final ok = await LandingActions.openEmail(
      email: AppConstants.supportEmail,
      subject: 'Solicitud de digitalización web — ${_company.text.trim()}',
      body: _buildMessageBody(),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      LandingActions.showSnackBar(
        context,
        'Se abrió tu correo con el mensaje listo.',
      );
    } else if (mounted) {
      LandingActions.showSnackBar(
        context,
        'No se pudo abrir el correo. Escríbenos a ${AppConstants.supportEmail}.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primaryBlack,
      child: SizedBox(
        width: double.infinity,
        child: ResponsiveContainer(
          child: AnimatedSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionEyebrow(text: WebSurveyConstants.eyebrow),
                const SizedBox(height: AppSpacing.md),
                SectionTitle(
                  title: WebSurveyConstants.title,
                  alignment: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                SectionSubtitle(
                  subtitle: WebSurveyConstants.description,
                  alignment: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                FormCard(
                  child: _showChannelStep
                      ? _buildChannelStep(context)
                      : _buildForm(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '1. Datos de contacto',
            style: AppTypography.subtitle(context).copyWith(fontSize: 18),
          ),
          const SizedBox(height: AppSpacing.md),
          _pair(isMobile, [
            CiervoTextField(
              controller: _name,
              label: 'Nombre completo',
              isRequired: true,
              autofillHints: const [AutofillHints.name],
              maxLength: 120,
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
              items: WebSurveyConstants.countries,
              isRequired: true,
              onChanged: (v) => setState(() => _country = v),
              validator: (v) =>
                  RegistrationValidators.selection(v, WebSurveyConstants.errSelect),
            ),
          ]),
          _field(
            CiervoTextField(
              controller: _city,
              label: 'Ciudad',
              isRequired: true,
              autofillHints: const [AutofillHints.addressCity],
              maxLength: 80,
              validator: RegistrationValidators.required,
            ),
          ),
          const FormSectionDivider(label: 'Tu empresa'),
          Text(
            '2. Sobre tu negocio',
            style: AppTypography.subtitle(context).copyWith(fontSize: 18),
          ),
          const SizedBox(height: AppSpacing.md),
          _field(
            CiervoTextField(
              controller: _company,
              label: 'Nombre de la empresa',
              isRequired: true,
              autofillHints: const [AutofillHints.organizationName],
              maxLength: 120,
              validator: RegistrationValidators.required,
            ),
          ),
          _field(
            CiervoTextField(
              controller: _activity,
              label: '¿A qué se dedica tu empresa?',
              isRequired: true,
              maxLines: 2,
              maxLength: 300,
              textInputAction: TextInputAction.newline,
              validator: RegistrationValidators.required,
            ),
          ),
          _field(
            CiervoDropdownField(
              label: '¿Quieres digitalizar tu empresa y pasarte al mundo web?',
              value: _digitizeIntent,
              items: WebSurveyConstants.digitizeIntent,
              isRequired: true,
              onChanged: (v) => setState(() => _digitizeIntent = v),
              validator: (v) =>
                  RegistrationValidators.selection(v, WebSurveyConstants.errSelect),
            ),
          ),
          _field(
            CiervoDropdownField(
              label: '¿Ya tienes página web?',
              value: _hasWebsite,
              items: WebSurveyConstants.hasWebsite,
              isRequired: true,
              onChanged: (v) => setState(() => _hasWebsite = v),
              validator: (v) =>
                  RegistrationValidators.selection(v, WebSurveyConstants.errSelect),
            ),
          ),
          _field(
            CiervoDropdownField(
              label: '¿Tienes redes sociales?',
              value: _hasSocial,
              items: WebSurveyConstants.hasSocial,
              isRequired: true,
              onChanged: (v) => setState(() => _hasSocial = v),
              validator: (v) =>
                  RegistrationValidators.selection(v, WebSurveyConstants.errSelect),
            ),
          ),
          if (_hasSocial != null &&
              _hasSocial != WebSurveyConstants.hasSocial.last)
            _field(
              CiervoTextField(
                controller: _socialLinks,
                label: 'Enlaces de redes (opcional)',
                hint: 'Instagram, Facebook, TikTok…',
                maxLength: 300,
              ),
            ),
          const FormSectionDivider(label: 'Qué necesitas'),
          Text(
            '3. Alcance del proyecto',
            style: AppTypography.subtitle(context).copyWith(fontSize: 18),
          ),
          const SizedBox(height: AppSpacing.md),
          CiervoMultiSelectField(
            label: '¿Qué te gustaría incluir? *',
            options: WebSurveyConstants.needsOptions,
            selected: _needs,
            onToggle: _toggleNeed,
            errorText: _needsError ? WebSurveyConstants.errNeeds : null,
          ),
          const SizedBox(height: AppSpacing.md),
          _field(
            CiervoDropdownField(
              label: '¿Ya sabes qué quieres o necesitas orientación?',
              value: _clarity,
              items: WebSurveyConstants.clarityLevel,
              isRequired: true,
              onChanged: (v) => setState(() => _clarity = v),
              validator: (v) =>
                  RegistrationValidators.selection(v, WebSurveyConstants.errSelect),
            ),
          ),
          _field(
            CiervoDropdownField(
              label: '¿Tienes logo, fotos y textos listos?',
              value: _assets,
              items: WebSurveyConstants.assetsReady,
              isRequired: true,
              onChanged: (v) => setState(() => _assets = v),
              validator: (v) =>
                  RegistrationValidators.selection(v, WebSurveyConstants.errSelect),
            ),
          ),
          const FormSectionDivider(label: 'Presupuesto'),
          Text(
            '4. Inversión',
            style: AppTypography.subtitle(context).copyWith(fontSize: 18),
          ),
          const SizedBox(height: AppSpacing.md),
          _field(
            CiervoDropdownField(
              label: '¿Ya tienes un presupuesto pensado?',
              value: _budgetPlanned,
              items: WebSurveyConstants.budgetPlanned,
              isRequired: true,
              onChanged: (v) => setState(() {
                _budgetPlanned = v;
                if (!_wantsBudgetAmount) _budgetRange = null;
              }),
              validator: (v) =>
                  RegistrationValidators.selection(v, WebSurveyConstants.errSelect),
            ),
          ),
          if (_wantsBudgetAmount)
            _field(
              CiervoDropdownField(
                label: '¿Cuánto piensas invertir aproximadamente?',
                value: _budgetRange,
                items: WebSurveyConstants.budgetRanges,
                isRequired: true,
                onChanged: (v) => setState(() => _budgetRange = v),
                validator: (v) => RegistrationValidators.selection(
                  v,
                  WebSurveyConstants.errBudgetAmount,
                ),
              ),
            ),
          _field(
            CiervoTextField(
              controller: _comments,
              label: 'Comentarios adicionales (opcional)',
              maxLines: 3,
              maxLength: 500,
              textInputAction: TextInputAction.newline,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            WebSurveyConstants.submitHint,
            style: AppTypography.caption(context),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: WebSurveyConstants.continueLabel,
            onPressed: _goToChannelStep,
            isExpanded: true,
          ),
        ],
      ),
    );
  }

  Widget _buildChannelStep(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          WebSurveyConstants.channelTitle,
          style: AppTypography.subtitle(context),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          WebSurveyConstants.channelDescription,
          style: AppTypography.bodySmall(context),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        if (isMobile)
          Column(
            children: [
              PrimaryButton(
                label: WebSurveyConstants.sendWhatsappLabel,
                onPressed: _sending ? null : _sendWhatsapp,
                isLoading: _sending,
                isExpanded: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: WebSurveyConstants.sendEmailLabel,
                onPressed: _sending ? null : _sendEmail,
                isExpanded: true,
              ),
            ],
          )
        else
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              PrimaryButton(
                label: WebSurveyConstants.sendWhatsappLabel,
                onPressed: _sending ? null : _sendWhatsapp,
                isLoading: _sending,
              ),
              SecondaryButton(
                label: WebSurveyConstants.sendEmailLabel,
                onPressed: _sending ? null : _sendEmail,
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: TextButton(
            onPressed: _sending
                ? null
                : () => setState(() => _showChannelStep = false),
            child: Text(
              'Volver a editar respuestas',
              style: AppTypography.bodySmall(context).copyWith(
                color: AppColors.gold,
              ),
            ),
          ),
        ),
      ],
    );
  }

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

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Campo de texto con la identidad de Ciervo Club.
///
/// Usa el `inputDecorationTheme` global (borde dorado en foco, error accesible)
/// y expone etiqueta visible, texto de ayuda, `autofillHints` (mapeado a
/// `autocomplete` en web) y validación.
class CiervoTextField extends StatelessWidget {
  const CiervoTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.isRequired = false,
    this.keyboardType = TextInputType.text,
    this.autofillHints,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool isRequired;
  final TextInputType keyboardType;
  final List<String>? autofillHints;
  final int maxLines;
  final int? maxLength;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      maxLines: maxLines,
      maxLength: maxLength,
      textInputAction: textInputAction,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: AppTypography.body(context).copyWith(
        fontSize: 16,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        hintText: hint,
        helperText: hint,
        helperMaxLines: 3,
        counterText: '',
      ),
    );
  }
}

/// Selector desplegable integrado con `Form`.
class CiervoDropdownField extends StatelessWidget {
  const CiervoDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isRequired = false,
    this.validator,
  });

  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final bool isRequired;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      dropdownColor: AppColors.surface,
      style: AppTypography.body(context).copyWith(
        fontSize: 16,
        color: AppColors.textPrimary,
      ),
      icon: const Icon(Icons.expand_more, color: AppColors.textSecondary),
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
      ),
      validator: validator,
      onChanged: onChanged,
      items: [
        for (final item in items)
          DropdownMenuItem<String>(value: item, child: Text(item)),
      ],
    );
  }
}

/// Selección múltiple con chips. La validación se maneja externamente mediante
/// [errorText] (el estado vive en el widget padre del formulario).
class CiervoMultiSelectField extends StatelessWidget {
  const CiervoMultiSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.errorText,
  });

  final String label;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall(context).copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final option in options)
              FilterChip(
                label: Text(option),
                selected: selected.contains(option),
                onSelected: (_) => onToggle(option),
                showCheckmark: false,
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.gold.withValues(alpha: 0.2),
                labelStyle: AppTypography.bodySmall(context).copyWith(
                  color: selected.contains(option)
                      ? AppColors.gold
                      : AppColors.textSecondary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: BorderSide(
                    color: selected.contains(option)
                        ? AppColors.gold
                        : AppColors.divider,
                  ),
                ),
              ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorText!,
            style: AppTypography.caption(context).copyWith(
              color: AppColors.error,
            ),
          ),
        ],
      ],
    );
  }
}

/// Checkbox de consentimiento con enlace a la política de privacidad.
class CiervoConsentCheckbox extends StatefulWidget {
  const CiervoConsentCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.text,
    this.linkLabel,
    this.onLinkTap,
    this.errorText,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String text;
  final String? linkLabel;
  final VoidCallback? onLinkTap;
  final String? errorText;

  @override
  State<CiervoConsentCheckbox> createState() => _CiervoConsentCheckboxState();
}

class _CiervoConsentCheckboxState extends State<CiervoConsentCheckbox> {
  TapGestureRecognizer? _recognizer;

  @override
  void initState() {
    super.initState();
    if (widget.linkLabel != null && widget.onLinkTap != null) {
      _recognizer = TapGestureRecognizer()..onTap = widget.onLinkTap;
    }
  }

  @override
  void dispose() {
    _recognizer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = AppTypography.bodySmall(context);
    final hasError = widget.errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: Checkbox(
                value: widget.value,
                onChanged: (v) => widget.onChanged(v ?? false),
                activeColor: AppColors.gold,
                checkColor: AppColors.primaryBlack,
                side: BorderSide(
                  color: hasError ? AppColors.error : AppColors.textSecondary,
                  width: 1.5,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _buildLabel(baseStyle),
              ),
            ),
          ],
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Text(
              widget.errorText!,
              style: AppTypography.caption(context).copyWith(
                color: AppColors.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLabel(TextStyle baseStyle) {
    if (widget.linkLabel == null || _recognizer == null) {
      return Text(widget.text, style: baseStyle);
    }

    final parts = widget.text.split(widget.linkLabel!);
    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: parts.first),
          TextSpan(
            text: widget.linkLabel,
            style: baseStyle.copyWith(
              color: AppColors.gold,
              decoration: TextDecoration.underline,
            ),
            recognizer: _recognizer,
          ),
          if (parts.length > 1) TextSpan(text: parts.sublist(1).join(widget.linkLabel!)),
        ],
      ),
    );
  }
}

/// Campo honeypot invisible pero accesible para navegadores/bots. Debe quedar
/// vacío; si un bot lo completa, el servidor descarta la solicitud.
class HoneypotField extends StatelessWidget {
  const HoneypotField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    // Fuera de la pantalla: no visible pero presente en el DOM.
    return ExcludeSemantics(
      child: SizedBox(
        width: 1,
        height: 1,
        child: Opacity(
          opacity: 0,
          child: TextField(
            controller: controller,
            autofillHints: const [],
            decoration: const InputDecoration(
              labelText: 'Empresa (no completar)',
            ),
          ),
        ),
      ),
    );
  }
}

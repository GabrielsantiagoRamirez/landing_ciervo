import '../../../core/constants/registration_constants.dart';

/// Validadores compartidos por los formularios de registro.
abstract final class RegistrationValidators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final RegExp _phone = RegExp(r'^[0-9+()\s-]{7,20}$');

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return RegistrationConstants.errRequired;
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return RegistrationConstants.errRequired;
    if (!_email.hasMatch(v)) return RegistrationConstants.errEmail;
    return null;
  }

  static String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return RegistrationConstants.errRequired;
    if (!_phone.hasMatch(v)) return RegistrationConstants.errPhone;
    return null;
  }

  /// Validador opcional de teléfono (permite vacío).
  static String? optionalPhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (!_phone.hasMatch(v)) return RegistrationConstants.errPhone;
    return null;
  }

  static String? selection(String? value, String message) {
    if (value == null || value.isEmpty) return message;
    return null;
  }
}

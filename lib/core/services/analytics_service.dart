import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Registro de eventos de conversión sin información personal.
///
/// Si la landing tiene configurado Google Analytics (`gtag`), envía el evento;
/// si no, no hace nada. Nunca se envían nombre, correo, teléfono, dirección ni
/// descripciones: solo el nombre del evento.
abstract final class Analytics {
  // Eventos de comercios
  static const String commerceFormStarted = 'commerce_form_started';
  static const String commerceFormSubmitted = 'commerce_form_submitted';
  static const String commerceFormSuccess = 'commerce_form_success';
  static const String commerceFormError = 'commerce_form_error';

  // Eventos de usuarios
  static const String userFormStarted = 'user_form_started';
  static const String userFormSubmitted = 'user_form_submitted';
  static const String userFormSuccess = 'user_form_success';
  static const String userFormError = 'user_form_error';

  // Otros
  static const String commercePanelClicked = 'commerce_panel_clicked';
  static const String appDownloadClicked = 'app_download_clicked';

  static void logEvent(String name) {
    try {
      final gtag = globalContext.getProperty<JSAny?>('gtag'.toJS);
      if (gtag.isDefinedAndNotNull && gtag.typeofEquals('function')) {
        (gtag as JSFunction)
            .callAsFunction(null, 'event'.toJS, name.toJS);
      }
    } catch (_) {
      // La analítica nunca debe romper la UI.
    }
  }
}

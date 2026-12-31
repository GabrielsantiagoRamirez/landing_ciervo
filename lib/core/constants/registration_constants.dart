/// Textos, opciones y mensajes de los formularios de registro de comercios y
/// de prerregistro de usuarios. Centralizado para mantener una sola fuente de
/// verdad y facilitar ajustes de copy/SEO.
abstract final class RegistrationConstants {
  // ------------------------------------------------------------------
  // Común
  // ------------------------------------------------------------------
  static const List<String> countries = ['Colombia', 'Chile', 'Otro'];

  static const String privacyConsentText =
      'He leído y acepto la Política de Privacidad y autorizo el tratamiento de '
      'mis datos para que Ciervo Club pueda contactarme.';
  static const String privacyConsentLinkLabel = 'Política de Privacidad';
  static const String privacyClarification =
      'Usaremos tus datos únicamente para atender tu solicitud y enviarte '
      'información relacionada con Ciervo Club.';
  static const String marketingConsentText =
      'Quiero recibir novedades, promociones y lanzamientos de Ciervo Club.';

  static const String genericErrorMessage =
      'No fue posible procesar la solicitud. Inténtalo nuevamente en unos '
      'minutos o escríbenos por correo.';
  static const String networkErrorMessage =
      'No pudimos conectar con el servidor. Revisa tu conexión e inténtalo de '
      'nuevo.';

  // Mensajes de error de validación
  static const String errRequired = 'Este campo es obligatorio.';
  static const String errEmail = 'Ingresa un correo electrónico válido.';
  static const String errPhone = 'Ingresa un número de teléfono válido.';
  static const String errSelectCountry = 'Selecciona el país.';
  static const String errSelectCategory = 'Selecciona la categoría.';
  static const String errConsent = 'Debes aceptar la política de privacidad.';
  static const String errSelectAtLeastOne = 'Selecciona al menos una opción.';

  // ------------------------------------------------------------------
  // Registro de comercios
  // ------------------------------------------------------------------
  static const String commerceFormEyebrow = 'REGISTRO PARA COMERCIOS';
  static const String commerceFormTitle =
      'Tu próximo cliente podría estar buscándote en Ciervo Club';
  static const String commerceFormDescription =
      'Cuéntanos sobre tu establecimiento. Nuestro equipo revisará la '
      'información y te contactará para ayudarte a formar parte del ecosistema '
      'Ciervo.';

  static const String commerceSubmitLabel = 'Enviar solicitud';
  static const String commerceSubmittingLabel = 'Enviando solicitud…';
  static const String commerceSuccessTitle =
      '¡Tu comercio ya inició su camino en Ciervo Club!';
  static const String commerceSuccessMessage =
      'Recibimos tu información correctamente. Nuestro equipo revisará la '
      'solicitud y se pondrá en contacto contigo.';
  static const String commercePanelHelper =
      'Si ya tienes una cuenta comercial, inicia sesión en el panel.';

  static const List<String> commerceCategories = [
    'Restaurante',
    'Bar',
    'Café',
    'Hotel o alojamiento',
    'Entretenimiento',
    'Turismo',
    'Belleza y bienestar',
    'Comercio y productos',
    'Servicios',
    'Eventos',
    'Otro',
  ];

  static const List<String> commerceObjectives = [
    'Dar a conocer mi negocio',
    'Publicar promociones',
    'Recibir reservas',
    'Conseguir nuevos clientes',
    'Administrar mi presencia digital',
    'Hacer publicidad',
    'Conocer los planes para comercios',
    'Otro',
  ];

  // ------------------------------------------------------------------
  // Registro / prerregistro de usuarios
  // ------------------------------------------------------------------
  static const String userFormEyebrow = 'ÚNETE A CIERVO';
  static const String userFormTitle = 'Tu próxima experiencia comienza aquí';
  static const String userFormDescription =
      'Regístrate para conocer negocios, descubrir beneficios, encontrar nuevos '
      'planes y recibir información para empezar a usar Ciervo Club.';
  static const String userPreRegistrationNote =
      'Este es un prerregistro de interés: te enviaremos información y acceso '
      'cuando la app esté disponible. No crea una cuenta activa todavía.';

  static const String userSubmitLabel = 'Quiero ser parte de Ciervo';
  static const String userSubmittingLabel = 'Registrando interés…';
  static const String userSuccessTitle = '¡Bienvenido a la manada!';
  static const String userSuccessMessage =
      'Recibimos tus datos. Te enviaremos información para que puedas comenzar a '
      'descubrir Ciervo Club.';

  static const List<String> userInterests = [
    'Restaurantes y gastronomía',
    'Eventos',
    'Turismo',
    'Entretenimiento',
    'Promociones y beneficios',
    'Reservas',
    'Negocios cercanos',
    'Experiencias familiares',
    'Ciervo Kids',
    'Otro',
  ];
}

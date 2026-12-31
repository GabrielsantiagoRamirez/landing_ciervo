/// Textos y opciones de la encuesta de digitalización / desarrollo web.
abstract final class WebSurveyConstants {
  static const String sectionKey = 'digitalizacion-web';

  static const String eyebrow = 'DIGITALIZA TU EMPRESA';
  static const String title = '¿Quieres una página web que haga crecer tu marca?';
  static const String description =
      'Responde esta breve encuesta. Con tu información te orientamos para '
      'diseñar y desarrollar una presencia web profesional para tu empresa.';

  static const String submitHint =
      'Cuando termines, elige cómo enviarnos tu solicitud: WhatsApp o correo.';

  static const String sendWhatsappLabel = 'Enviar por WhatsApp';
  static const String sendEmailLabel = 'Enviar por correo';
  static const String continueLabel = 'Continuar';
  static const String channelTitle = '¿Cómo quieres enviarnos tu solicitud?';
  static const String channelDescription =
      'Te abriremos WhatsApp o tu correo con un mensaje listo que incluye todas '
      'tus respuestas.';

  static const String successTitle = '¡Listo!';
  static const String successMessage =
      'Tu mensaje quedó preparado. Si no se abrió la app, vuelve a elegir el canal.';

  static const List<String> countries = [
    'Colombia',
    'Chile',
    'México',
    'Perú',
    'Argentina',
    'Ecuador',
    'España',
    'Estados Unidos',
    'Otro',
  ];

  static const List<String> digitizeIntent = [
    'Sí, quiero digitalizar mi empresa',
    'Estoy explorando opciones',
    'Aún no estoy seguro',
  ];

  static const List<String> hasWebsite = [
    'No tengo página web',
    'Sí, pero es básica',
    'Sí, y quiero mejorarla o renovarla',
  ];

  static const List<String> hasSocial = [
    'Sí, activas',
    'Algunas, poco actualizadas',
    'No tengo redes sociales',
  ];

  static const List<String> clarityLevel = [
    'Sé exactamente qué quiero',
    'Tengo ideas parciales',
    'Quiero que me asesoren de cero',
  ];

  static const List<String> assetsReady = [
    'Sí: logo, fotos y textos',
    'Parcialmente',
    'Todavía no',
  ];

  static const List<String> needsOptions = [
    'Página web corporativa / institucional',
    'Catálogo de productos o servicios',
    'Tienda online / pagos',
    'Reservas o citas en línea',
    'Landing para campañas',
    'Panel para editar contenidos',
    'Integración con redes sociales',
    'SEO y posicionamiento',
    'Otro',
  ];

  static const List<String> budgetPlanned = [
    'Sí, tengo un presupuesto pensado',
    'Aún no lo he definido',
  ];

  static const List<String> budgetRanges = [
    'Menos de \$500 USD',
    '\$500 – \$1.500 USD',
    '\$1.500 – \$3.000 USD',
    '\$3.000 – \$6.000 USD',
    'Más de \$6.000 USD',
    'Prefiero hablarlo',
  ];

  static const String errRequired = 'Este campo es obligatorio.';
  static const String errEmail = 'Ingresa un correo electrónico válido.';
  static const String errPhone = 'Ingresa un número de teléfono válido.';
  static const String errSelect = 'Selecciona una opción.';
  static const String errNeeds = 'Selecciona al menos una necesidad.';
  static const String errBudgetAmount =
      'Indica el rango de inversión o elige “Prefiero hablarlo”.';
}

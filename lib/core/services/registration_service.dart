import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/registration_constants.dart';

/// Resultado normalizado de un envío de formulario.
class SubmissionResult {
  const SubmissionResult({required this.success, required this.message});

  final bool success;
  final String message;
}

/// Servicio reutilizable para enviar formularios a las funciones serverless.
///
/// Hace `POST` de JSON al mismo origen (Netlify Functions) y devuelve un
/// resultado consistente. No almacena datos personales ni los registra.
abstract final class RegistrationService {
  static const Duration _timeout = Duration(seconds: 20);

  static Future<SubmissionResult> submit({
    required String path,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final uri = Uri.base.resolve(path);
      final response = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      Map<String, dynamic> data = const {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {
        // Respuesta no-JSON: se trata como error genérico más abajo.
      }

      final ok = response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data['success'] == true;

      final message = (data['message'] is String)
          ? data['message'] as String
          : (ok
              ? 'Solicitud recibida correctamente.'
              : RegistrationConstants.genericErrorMessage);

      return SubmissionResult(success: ok, message: message);
    } on TimeoutException {
      return const SubmissionResult(
        success: false,
        message: RegistrationConstants.networkErrorMessage,
      );
    } catch (_) {
      return const SubmissionResult(
        success: false,
        message: RegistrationConstants.networkErrorMessage,
      );
    }
  }
}

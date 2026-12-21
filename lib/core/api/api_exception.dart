/// Errores de dominio tipificados producidos por el cliente del API.
///
/// Todos exponen un [userMessage] accionable y seguro: nunca contienen
/// trazas, tokens ni detalles internos del servidor.
sealed class ApiException implements Exception {
  /// Mensaje seguro y accionable para mostrar a la usuaria.
  final String userMessage;

  /// Código HTTP asociado cuando la falla proviene de una respuesta del API.
  final int? statusCode;

  /// Crea un error de dominio con su mensaje seguro y código opcional.
  const ApiException(this.userMessage, {this.statusCode});

  /// Devuelve solo el mensaje seguro, sin detalles técnicos.
  @override
  String toString() => userMessage;
}

/// Error de validación devuelto por el API con estado 400 o 422.
final class ApiValidationException extends ApiException {
  /// Crea un error de validación con el código HTTP recibido.
  const ApiValidationException({int? statusCode})
    : super(
        'Revisa los datos ingresados: hay campos inválidos o incompletos.',
        statusCode: statusCode,
      );
}

/// Error de autenticación devuelto por el API con estado 401.
final class ApiUnauthorizedException extends ApiException {
  /// Crea un error de sesión no válida o expirada.
  const ApiUnauthorizedException({int? statusCode})
    : super(
        'Tu sesión expiró o no es válida. Vuelve a iniciar sesión.',
        statusCode: statusCode,
      );
}

/// Error de permisos devuelto por el API con estado 403.
final class ApiForbiddenException extends ApiException {
  /// Crea un error de permisos insuficientes para la operación.
  const ApiForbiddenException({int? statusCode})
    : super(
        'No tienes permisos para realizar esta acción en esta tienda.',
        statusCode: statusCode,
      );
}

/// Error de recurso inexistente devuelto por el API con estado 404.
final class ApiNotFoundException extends ApiException {
  /// Crea un error de recurso no encontrado.
  const ApiNotFoundException({int? statusCode})
    : super('No encontramos el recurso solicitado.', statusCode: statusCode);
}

/// Error de conflicto devuelto por el API con estado 409.
final class ApiConflictException extends ApiException {
  /// Crea un error de duplicado o solapamiento.
  const ApiConflictException({int? statusCode})
    : super(
        'Ya existe un registro con esos datos o el horario se solapa.',
        statusCode: statusCode,
      );
}

/// Error interno del servidor devuelto por el API con estado 5xx.
final class ApiServerException extends ApiException {
  /// Crea un error de servidor no disponible.
  const ApiServerException({int? statusCode})
    : super(
        'El servicio no está disponible en este momento. '
        'Intenta nuevamente más tarde.',
        statusCode: statusCode,
      );
}

/// Error de red al no poder conectar con el API.
final class ApiNetworkException extends ApiException {
  /// Crea un error de conectividad sin exponer detalles técnicos.
  const ApiNetworkException()
    : super(
        'No pudimos conectarnos con el servidor. '
        'Revisa tu conexión e intenta nuevamente.',
      );
}

/// Error de tiempo de espera agotado al comunicarse con el API.
final class ApiTimeoutException extends ApiException {
  /// Crea un error de timeout con mensaje accionable.
  const ApiTimeoutException()
    : super('El servidor tardó demasiado en responder. Intenta nuevamente.');
}

/// Error de respuesta malformada o inesperada del API.
final class ApiInvalidResponseException extends ApiException {
  /// Crea un error de respuesta inválida sin exponer el cuerpo recibido.
  const ApiInvalidResponseException()
    : super('Recibimos una respuesta inesperada del servidor.');
}

/// Error de solicitud con estado HTTP no mapeado explícitamente.
final class ApiUnexpectedStatusException extends ApiException {
  /// Crea un error para códigos HTTP 4xx no contemplados.
  const ApiUnexpectedStatusException({int? statusCode})
    : super(
        'No pudimos completar la solicitud. Intenta nuevamente.',
        statusCode: statusCode,
      );
}

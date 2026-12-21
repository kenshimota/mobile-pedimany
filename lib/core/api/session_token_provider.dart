/// Proveedor inyectable del token de sesión para las peticiones al API.
abstract interface class SessionTokenProvider {
  /// Devuelve el token vigente o `null` cuando no hay sesión activa.
  ///
  /// Se declara asíncrono para permitir en el futuro lectura desde
  /// Keychain/Keystore sin cambiar el contrato del cliente HTTP.
  Future<String?> getToken();
}

/// Proveedor sin sesión que se usa hasta implementar el flujo de login.
class NoSessionTokenProvider implements SessionTokenProvider {
  /// Crea un proveedor que nunca adjunta token de autorización.
  const NoSessionTokenProvider();

  /// Devuelve siempre `null` porque aún no existe autenticación.
  @override
  Future<String?> getToken() async => null;
}

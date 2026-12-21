import '../api/api_exception.dart';

/// Estado reutilizable de una carga asíncrona en la interfaz.
sealed class AsyncState<T> {
  /// Crea el estado base de una carga asíncrona.
  const AsyncState();

  /// Crea un estado de carga en curso.
  factory AsyncState.loading() = AsyncLoading<T>;

  /// Crea un estado con datos disponibles.
  factory AsyncState.data(T data) = AsyncData<T>;

  /// Crea un estado vacío con un mensaje opcional.
  factory AsyncState.empty({String? message}) = AsyncEmpty<T>;

  /// Crea un estado de error con un mensaje opcional seguro.
  factory AsyncState.error(Object error, {String? message}) = AsyncError<T>;
}

/// Estado que indica que la carga sigue en curso.
final class AsyncLoading<T> extends AsyncState<T> {
  /// Crea un estado de carga.
  const AsyncLoading();
}

/// Estado con datos cargados correctamente.
final class AsyncData<T> extends AsyncState<T> {
  /// Datos obtenidos de la carga.
  final T data;

  /// Crea un estado con los [data] obtenidos.
  const AsyncData(this.data);
}

/// Estado que indica que no hay resultados que mostrar.
final class AsyncEmpty<T> extends AsyncState<T> {
  /// Mensaje opcional para explicar el estado vacío.
  final String? message;

  /// Crea un estado vacío con el [message] indicado.
  const AsyncEmpty({this.message});
}

/// Estado que indica que la carga falló.
final class AsyncError<T> extends AsyncState<T> {
  /// Error capturado durante la carga.
  final Object error;

  /// Mensaje seguro opcional que reemplaza la descripción del error.
  final String? message;

  /// Crea un estado de error con su causa y mensaje seguro opcional.
  const AsyncError(this.error, {this.message});
}

/// Obtiene un mensaje seguro para la usuaria a partir de un error capturado.
///
/// Nunca devuelve trazas ni detalles internos: usa el [override], el
/// [ApiException.userMessage] cuando existe o un texto genérico.
String safeErrorMessageFor(Object error, {String? override}) {
  final String? custom = override?.trim();
  if (custom != null && custom.isNotEmpty) {
    return custom;
  }
  if (error is ApiException) {
    return error.userMessage;
  }
  return 'Ocurrió un error inesperado. Intenta nuevamente.';
}

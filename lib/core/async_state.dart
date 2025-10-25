import 'package:flutter/material.dart';

/// Коллбеки для состояния инициализации.
typedef InitialCallback = void Function();

/// Коллбек для состояния загрузки.
typedef LoadingCallback<T> = void Function(T? data);

/// Коллбек для состояния ошибки, принимающий объект ошибки и стек-трейс.
typedef ElseCallback = void Function();

/// Коллбек для состояния успешного завершения, принимающий данные типа [T].
typedef SuccessCallback<T> = void Function(T data);

/// Коллбек для состояния ошибки, принимающий объект ошибки и стек-трейс.
typedef ErrorCallback = void Function(Object error, StackTrace stackTrace);

/// Состояние асинхронной операции.
@immutable
sealed class AsyncState<T> {
  const AsyncState();

  /// Фабрика для создания состояния загрузки.
  const factory AsyncState.loading([T? value]) = AsyncLoading<T>;

  /// Фабрика для создания начального состояния.
  const factory AsyncState.initial() = AsyncInitial<T>;

  /// Фабрика для создания состояния успешного завершения с данными.
  const factory AsyncState.success(T data) = AsyncSuccess<T>;

  /// Фабрика для создания состояния ошибки с объектом ошибки и стек-трейсом.
  const factory AsyncState.error({
    required Object error,
    required StackTrace stackTrace,
  }) = AsyncError<T>;

  /// Возвращает true, если состояние является начальным.
  bool get isInitial => this is AsyncInitial<T>;

  /// Возвращает true, если состояние является загрузкой.
  bool get isLoading => this is AsyncLoading<T>;

  /// Возвращает true, если состояние является загрузкой с данными.
  bool get isLoadingWithData =>
      this is AsyncLoading<T> && (this as AsyncLoading<T>).value != null;

  /// Возвращает true, если состояние является успехом.
  bool get isSuccess => this is AsyncSuccess<T>;

  /// Возвращает true, если состояние является ошибкой.
  bool get isError => this is AsyncError<T>;

  /// Возвращает данные, если состояние является успешным или загрузкой c данными.
  T? get dataOrNull {
    if (this is AsyncSuccess<T>) {
      return (this as AsyncSuccess<T>).data;
    }

    if (this is AsyncLoading<T>) {
      return (this as AsyncLoading<T>).value;
    }

    return null;
  }

  /// Выполняет действия в зависимости от текущего состояния.
  void when({
    required InitialCallback initial,
    required LoadingCallback<T> loading,
    required SuccessCallback<T> success,
    required ErrorCallback error,
  }) {
    if (this is AsyncInitial<T>) {
      initial();
    } else if (this is AsyncLoading<T>) {
      loading((this as AsyncLoading<T>).value);
    } else if (this is AsyncSuccess<T>) {
      success((this as AsyncSuccess<T>).data);
    } else if (this is AsyncError<T>) {
      final errorState = this as AsyncError<T>;
      error(errorState.error, errorState.stackTrace);
    }
  }

  /// Выполняет действия в зависимости от текущего состояния.
  void maybeWhen({
    InitialCallback? initial,
    LoadingCallback<T>? loading,
    SuccessCallback<T>? success,
    ErrorCallback? error,
  }) {
    if (this is AsyncInitial<T> && initial != null) {
      initial();
    } else if (this is AsyncLoading<T> && loading != null) {
      loading((this as AsyncLoading<T>).value);
    } else if (this is AsyncSuccess<T> && success != null) {
      success((this as AsyncSuccess<T>).data);
    } else if (this is AsyncError<T> && error != null) {
      final errorState = this as AsyncError<T>;
      error(errorState.error, errorState.stackTrace);
    }
  }

  /// Выполняет действия в зависимости от текущего состояния
  /// с возможностью возврата значения по умолчанию.
  ///
  /// Если ни одно из состояний не соответствует, вызывается [orElse].
  void maybeWhenOrElse({
    required ElseCallback orElse,
    InitialCallback? initial,
    LoadingCallback<T>? loading,
    SuccessCallback<T>? success,
    ErrorCallback? error,
  }) {
    if (this is AsyncInitial<T> && initial != null) {
      initial();
    } else if (this is AsyncLoading<T> && loading != null) {
      loading((this as AsyncLoading<T>).value);
    } else if (this is AsyncSuccess<T> && success != null) {
      success((this as AsyncSuccess<T>).data);
    } else if (this is AsyncError<T> && error != null) {
      final errorState = this as AsyncError<T>;
      error(errorState.error, errorState.stackTrace);
    } else {
      orElse();
    }
  }

  /// Преобразует состояние в другой тип состояния (map).
  R map<R>({
    required R Function() initial,
    required R Function(T?) loading,
    required R Function(T) success,
    required R Function(Object error, StackTrace stackTrace) error,
  }) {
    switch (this) {
      case AsyncInitial<T>():
        return initial();
      case AsyncLoading<T>():
        return loading((this as AsyncLoading<T>).value);
      case AsyncSuccess<T>():
        final asyncSuccess = this as AsyncSuccess<T>;
        return success(asyncSuccess.data);
      case AsyncError<T>():
        final asyncError = this as AsyncError<T>;
        return error(asyncError.error, asyncError.stackTrace);
    }
  }

  /// Преобразует состояние в другой тип состояния (map) с возможностью возврата значения по умолчанию.
  R mapOrElse<R>({
    required R Function() orElse,
    R Function()? initial,
    R Function(T? value)? loading,
    R Function(T)? success,
    R Function(Object error, StackTrace stackTrace)? error,
  }) {
    if (this is AsyncInitial<T> && initial != null) {
      return initial();
    } else if (this is AsyncLoading<T> && loading != null) {
      return loading((this as AsyncLoading<T>).value);
    } else if (this is AsyncSuccess<T> && success != null) {
      final asyncSuccess = this as AsyncSuccess<T>;
      return success(asyncSuccess.data);
    } else if (this is AsyncError<T> && error != null) {
      final asyncError = this as AsyncError<T>;
      return error(asyncError.error, asyncError.stackTrace);
    }

    return orElse();
  }

  @override
  String toString() => 'AsyncState<$T>';
}

/// Представляет начальное состояние асинхронной операции.
@immutable
final class AsyncInitial<T> extends AsyncState<T> {
  const AsyncInitial();

  @override
  String toString() => 'AsyncInitial<$T>()';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AsyncInitial<T>;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// Представляет состояние загрузки асинхронной операции.
@immutable
final class AsyncLoading<T> extends AsyncState<T> {
  const AsyncLoading([this.value]);

  final T? value;

  @override
  String toString() => 'AsyncLoading<$T>()';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AsyncLoading<T>;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// Представляет успешное завершение асинхронной операции с данными.
@immutable
final class AsyncSuccess<T> extends AsyncState<T> {
  /// [data] - данные, полученные в результате успешного завершения асинхронной операции.
  const AsyncSuccess(
    this.data,
  );

  final T data;

  @override
  String toString() => 'AsyncSuccess<$T>(data: $data)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AsyncSuccess<T> && other.data == data);

  @override
  int get hashCode => Object.hash(runtimeType, data);
}

/// Представляет ошибку асинхронной операции с объектом ошибки и стек-трейсом.
/// [error] - объект ошибки, который может быть любым типом.
/// [stackTrace] - стек-трейс, связанный с ошибкой, для отладки.
@immutable
final class AsyncError<T> extends AsyncState<T> {
  /// Создает состояние ошибки с объектом ошибки и стек-трейсом.
  ///
  /// [error] - объект ошибки, который может быть любым типом.
  /// [stackTrace] - стек-трейс, связанный с ошибкой, для отладки.
  const AsyncError({
    required this.error,
    required this.stackTrace,
  });

  final Object error;
  final StackTrace stackTrace;

  @override
  String toString() => 'AsyncError<$T>(error: $error, stackTrace: $stackTrace)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AsyncError<T> &&
          other.error == error &&
          other.stackTrace == stackTrace);

  @override
  int get hashCode => Object.hash(runtimeType, error, stackTrace);
}

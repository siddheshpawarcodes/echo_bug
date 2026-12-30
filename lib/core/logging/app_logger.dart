import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Centralized logger for EchoBug.
///
/// Debug builds print everything; release builds only warnings and errors.
class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 6,
      lineLength: 100,
      colors: false,
      printEmojis: true,
    ),
    level: kDebugMode ? Level.debug : Level.warning,
  );

  static void d(Object? message) => _logger.d(message);

  static void i(Object? message) => _logger.i(message);

  static void w(Object? message, {Object? error, StackTrace? stackTrace}) =>
      _logger.w(message, error: error, stackTrace: stackTrace);

  static void e(Object? message, {Object? error, StackTrace? stackTrace}) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}

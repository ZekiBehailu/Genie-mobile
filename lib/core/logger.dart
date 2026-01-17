import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart' as logger_pkg;

/// Production-ready logging utility
/// Replaces print() statements with structured logging
class AppLogger {
  static logger_pkg.Logger? _instance;

  static logger_pkg.Logger get instance {
    _instance ??= logger_pkg.Logger(
      printer: logger_pkg.PrettyPrinter(
        methodCount: kDebugMode ? 2 : 0, // Stack trace in debug only
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
        printEmojis: true,
        printTime: true,
      ),
      level: kDebugMode ? logger_pkg.Level.debug : logger_pkg.Level.warning,
      output: _MultiOutput([
        logger_pkg.ConsoleOutput(),
        // Add file output for production if needed
        // FileOutput(file: File('logs/app.log')),
      ]),
    );
    return _instance!;
  }

  /// Debug level logging (only in debug mode)
  static void d(String message, [dynamic error, StackTrace? stackTrace]) {
    instance.d(message, error: error, stackTrace: stackTrace);
  }

  /// Info level logging
  static void i(String message, [dynamic error, StackTrace? stackTrace]) {
    instance.i(message, error: error, stackTrace: stackTrace);
  }

  /// Warning level logging
  static void w(String message, [dynamic error, StackTrace? stackTrace]) {
    instance.w(message, error: error, stackTrace: stackTrace);
  }

  /// Error level logging
  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    instance.e(message, error: error, stackTrace: stackTrace);
  }

  /// Fatal error logging
  static void f(String message, [dynamic error, StackTrace? stackTrace]) {
    instance.f(message, error: error, stackTrace: stackTrace);
  }
}

/// Custom output that supports multiple outputs
class _MultiOutput extends logger_pkg.LogOutput {
  final List<logger_pkg.LogOutput> outputs;

  _MultiOutput(this.outputs);

  @override
  void output(logger_pkg.OutputEvent event) {
    for (final output in outputs) {
      output.output(event);
    }
  }
}

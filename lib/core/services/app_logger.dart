import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Centralized error/log handler.
/// Prints to console in debug, can be extended to Sentry/Crashlytics.
class AppLogger {
  AppLogger._();

  static void info(String message, {String? tag}) {
    final prefix = tag != null ? '[$tag] ' : '';
    dev.log('$prefix$message', name: 'APP');
    if (kDebugMode) debugPrint('[INFO] $prefix$message');
  }

  static void warning(String message, {String? tag}) {
    final prefix = tag != null ? '[$tag] ' : '';
    dev.log('$prefix$message', name: 'APP', level: 900);
    if (kDebugMode) debugPrint('[WARN] $prefix$message');
  }

  static void error(
    Object error, {
    StackTrace? stack,
    String? tag,
    String? userMessage,
  }) {
    final prefix = tag != null ? '[$tag] ' : '';
    dev.log(
      '$prefix$error',
      name: 'APP',
      level: 1000,
      error: error,
      stackTrace: stack,
    );
    if (kDebugMode) {
      debugPrint('[ERROR] $prefix$error');
      if (stack != null) debugPrint('$stack');
    }
    // TODO: Sentry.captureException(error, stackTrace: stack);
  }

  /// Shows a SnackBar error to the user AND logs to console.
  static void showError(
    BuildContext context, {
    required Object error,
    StackTrace? stack,
    String? tag,
    String? userMessage,
  }) {
    AppLogger.error(error, stack: stack, tag: tag);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userMessage ?? '$error'),
          backgroundColor: Colors.red[700],
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  /// Shows a success SnackBar + optional info log.
  static void showSuccess(BuildContext context, String message, {String? tag}) {
    info(message, tag: tag);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

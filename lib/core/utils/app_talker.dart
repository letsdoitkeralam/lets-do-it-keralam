import 'package:flutter/foundation.dart';

class AppTalker {
  /// Prints errors in red color with a clear label, message, and separator lines.
  static void error(String label, dynamic error, [StackTrace? stackTrace]) {
    final line = '═' * 70;
    final buffer = StringBuffer();
    buffer.write('\n\x1B[31m$line\n');
    buffer.write('  [TALKER ERROR] 🚨 LABEL: $label\n');
    buffer.write('  Message: $error\n');
    if (stackTrace != null) {
      buffer.write('  StackTrace:\n$stackTrace\n');
    }
    buffer.write('$line\x1B[0m\n');
    debugPrint(buffer.toString());
  }

  /// Prints warnings in orange color.
  static void warning(String label, String message) {
    final line = '─' * 70;
    debugPrint(
      '\n\x1B[38;5;208m$line\n  [TALKER WARNING] ⚠️ LABEL: $label\n  $message\n$line\x1B[0m\n',
    );
  }

  /// Prints general information in yellow color.
  static void info(String label, String message) {
    final line = '─' * 70;
    debugPrint(
      '\n\x1B[33m$line\n  [TALKER INFO] ℹ️ LABEL: $label\n  $message\n$line\x1B[0m\n',
    );
  }

  /// Prints notification logs in green color.
  static void notification(String label, String message) {
    final line = '─' * 70;
    debugPrint(
      '\n\x1B[32m$line\n  [NOTIFICATION] 🔔 LABEL: $label\n  $message\n$line\x1B[0m\n',
    );
  }
}

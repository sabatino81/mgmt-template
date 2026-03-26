import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String requireEnv(String key) {
    final value = dotenv.maybeGet(key);
    if (value == null || value.isEmpty) {
      throw Exception('Missing required env var: $key');
    }
    return value;
  }

  static String? maybeGet(String key) {
    try {
      return dotenv.maybeGet(key);
    } on Object {
      return null;
    }
  }
}

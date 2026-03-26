/// Client-side translation map for budget assumption fields stored in the DB.
/// When locale is the source language, returns the original value.
/// When another locale is active, returns the translated value.
///
/// Populate these maps with your own domain-specific assumption translations.
/// Keys should match the assumption parameter names stored in your database.
class AssumptionTranslations {
  AssumptionTranslations._();

  /// Translate the assumption `key` (parameter name).
  static String key(String original, String locale) {
    if (locale == 'it') return original;
    return _keys[original] ?? original;
  }

  /// Translate the `unit` field.
  static String? unit(String? original, String locale) {
    if (original == null || locale == 'it') return original;
    return _units[original] ?? original;
  }

  /// Translate the `notes` field.
  static String? notes(String? original, String locale) {
    if (original == null || locale == 'it') return original;
    return _notes[original] ?? original;
  }

  /// Translate the `benchmark_source` field.
  static String? benchmarkSource(String? original, String locale) {
    if (original == null || locale == 'it') return original;
    return _sources[original] ?? original;
  }

  // ═══════════════════════════════════════
  //  Parameter names (key column)
  //  Override with your own assumption key translations.
  // ═══════════════════════════════════════

  static const _keys = <String, String>{};

  // ═══════════════════════════════════════
  //  Units
  //  Override with your own unit translations.
  // ═══════════════════════════════════════

  static const _units = <String, String>{};

  // ═══════════════════════════════════════
  //  Notes
  //  Override with your own note translations.
  // ═══════════════════════════════════════

  static const _notes = <String, String>{};

  // ═══════════════════════════════════════
  //  Benchmark sources
  //  Override with your own benchmark source translations.
  // ═══════════════════════════════════════

  static const _sources = <String, String>{};
}

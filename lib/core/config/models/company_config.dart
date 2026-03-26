class CompanyConfig {
  const CompanyConfig({
    required this.id,
    required this.defaultLocale,
    required this.supportedLocales,
    required this.fiscalYearStart,
    required this.currency,
    required this.initialCash,
  });

  factory CompanyConfig.fromYaml(Map yaml) {
    final company = yaml['company'] as Map;
    return CompanyConfig(
      id: company['id'] as String,
      defaultLocale: company['defaultLocale'] as String,
      supportedLocales:
          (company['supportedLocales'] as List).map((e) => e as String).toList(),
      fiscalYearStart: company['fiscalYearStart'] as String,
      currency: company['currency'] as String,
      initialCash: (company['initialCash'] as num).toDouble(),
    );
  }

  final String id;
  final String defaultLocale;
  final List<String> supportedLocales;
  final String fiscalYearStart;
  final String currency;
  final double initialCash;
}

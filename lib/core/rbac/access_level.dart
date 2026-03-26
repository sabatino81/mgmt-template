/// Three access levels for menu items per role.
enum AccessLevel {
  /// Can enter and use the section normally.
  full,

  /// Sees the item in menu, can click, but lands on "Area Management" page.
  blocked,

  /// Item does not appear in menu. Direct URL redirects to /home.
  hidden,
}

/// Supported user roles stored in `profiles.role`.
abstract class AppRole {
  static const admin = 'admin';
  static const team = 'team';
  static const investor = 'investor';
  static const advisor = 'advisor';
  static const financialAdvisor = 'financial_advisor';
  static const auditor = 'auditor';
  static const partner = 'partner';
  static const guest = 'guest';
}

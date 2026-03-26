class NavigationConfig {
  const NavigationConfig({
    required this.sections,
    required this.settings,
  });

  factory NavigationConfig.fromYaml(Map yaml) {
    final sections = (yaml['sections'] as List)
        .map((e) => NavSection.fromYaml(e as Map))
        .toList();
    final settings = NavSection.fromYaml(yaml['settings'] as Map);
    return NavigationConfig(sections: sections, settings: settings);
  }

  final List<NavSection> sections;
  final NavSection settings;

  /// Flat list of all sections (including nested children).
  List<NavSection> get allFlat {
    final result = <NavSection>[];
    void collect(List<NavSection> items) {
      for (final item in items) {
        result.add(item);
        if (item.children != null) collect(item.children!);
      }
    }
    collect(sections);
    collect([settings]);
    return result;
  }
}

class NavSection {
  const NavSection({
    required this.id,
    required this.route,
    required this.icon,
    required this.activeIcon,
    required this.labelKey,
    this.page,
    this.placeholderTitle,
    this.placeholderSubtitle,
    this.placeholderIcon,
    this.placeholderBanner,
    this.children,
  });

  factory NavSection.fromYaml(Map yaml) {
    return NavSection(
      id: yaml['id'] as String,
      route: yaml['route'] as String,
      icon: yaml['icon'] as String,
      activeIcon: yaml['activeIcon'] as String,
      labelKey: yaml['labelKey'] as String,
      page: yaml['page'] as String?,
      placeholderTitle: yaml['placeholderTitle'] as String?,
      placeholderSubtitle: yaml['placeholderSubtitle'] as String?,
      placeholderIcon: yaml['placeholderIcon'] as String?,
      placeholderBanner: yaml['placeholderBanner'] as String?,
      children: yaml['children'] != null
          ? (yaml['children'] as List)
              .map((e) => NavSection.fromYaml(e as Map))
              .toList()
          : null,
    );
  }

  final String id;
  final String route;
  final String icon;
  final String activeIcon;
  final String labelKey;
  final String? page;
  final String? placeholderTitle;
  final String? placeholderSubtitle;
  final String? placeholderIcon;
  final String? placeholderBanner;
  final List<NavSection>? children;
}

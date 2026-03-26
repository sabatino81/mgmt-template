import 'package:flutter_riverpod/flutter_riverpod.dart';

class SidebarExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;

  // ignore: use_setters_to_change_properties
  void set(bool value) => state = value;
}

class SidebarSimulatoreExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

class SidebarDataRoomExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final sidebarExpandedProvider =
    NotifierProvider<SidebarExpandedNotifier, bool>(
  SidebarExpandedNotifier.new,
);

final sidebarSimulatoreExpandedProvider =
    NotifierProvider<SidebarSimulatoreExpandedNotifier, bool>(
  SidebarSimulatoreExpandedNotifier.new,
);

final sidebarDataRoomExpandedProvider =
    NotifierProvider<SidebarDataRoomExpandedNotifier, bool>(
  SidebarDataRoomExpandedNotifier.new,
);

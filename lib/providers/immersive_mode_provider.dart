import 'package:flutter_riverpod/flutter_riverpod.dart';

class ImmersiveModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  // ignore: use_setters_to_change_properties
  void set(bool value) => state = value;
}

/// When true, AdminLayout hides sidebar + header with animation.
final immersiveModeProvider = NotifierProvider<ImmersiveModeNotifier, bool>(
  ImmersiveModeNotifier.new,
);

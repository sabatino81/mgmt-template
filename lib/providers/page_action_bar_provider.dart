import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stato dell'action bar sotto la top bar.
@immutable
class PageActionBarState {
  const PageActionBarState({this.actionBar});
  final Widget? actionBar;
  static const empty = PageActionBarState();
}

class PageActionBarNotifier extends Notifier<PageActionBarState> {
  @override
  PageActionBarState build() => PageActionBarState.empty;

  void set(Widget? actionBar) {
    state = PageActionBarState(actionBar: actionBar);
  }

  void clear() {
    state = PageActionBarState.empty;
  }
}

final pageActionBarProvider =
    NotifierProvider<PageActionBarNotifier, PageActionBarState>(
  PageActionBarNotifier.new,
);

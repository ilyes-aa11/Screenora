import 'package:flutter/foundation.dart';

import '../core/navigation/app_tab.dart';

/// Which bottom-navigation tab is open.
///
/// Can also ask the App limits tab to open the editor for one app,
/// e.g. after tapping "TikTok reached its limit".
class NavigationController extends ChangeNotifier {
  AppTab _current = AppTab.overview;
  String? _appToEdit;
  int _editRequest = 0;

  AppTab get current => _current;

  /// App whose limit editor should open when App limits is shown.
  String? get appToEdit => _appToEdit;

  /// Changes every time a new edit is requested, so the App limits screen
  /// can tell a fresh request from one it has already handled.
  int get editRequest => _editRequest;

  void go(AppTab tab, {String? editApp}) {
    _current = tab;
    _appToEdit = editApp;
    if (editApp != null) _editRequest++;
    notifyListeners();
  }

  /// Back to the first tab, without notifying (used while signing in).
  void reset() {
    _current = AppTab.overview;
    _appToEdit = null;
  }
}

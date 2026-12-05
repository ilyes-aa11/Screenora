import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/navigation/app_tab.dart';

part 'navigation_state.dart';

/// Which bottom-navigation tab is open.
///
/// Can also ask the App limits tab to open the editor for one app,
/// e.g. after tapping "TikTok reached its limit".
class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(const NavigationState());

  void go(AppTab tab, {String? editApp}) {
    emit(NavigationState(
      current: tab,
      appToEdit: editApp,
      editRequest: editApp != null ? state.editRequest + 1 : state.editRequest,
    ));
  }

  /// Back to the first tab (used when a new session starts).
  void reset() => emit(NavigationState(editRequest: state.editRequest));
}

part of 'navigation_cubit.dart';

/// Which bottom-navigation tab is open, plus a pending "edit this app" request.
class NavigationState extends Equatable {
  const NavigationState({
    this.current = AppTab.overview,
    this.appToEdit,
    this.editRequest = 0,
  });

  final AppTab current;

  /// App whose limit editor should open when App limits is shown.
  final String? appToEdit;

  /// Changes every time a new edit is requested, so the App limits screen
  /// can tell a fresh request from one it has already handled.
  final int editRequest;

  @override
  List<Object?> get props => [current, appToEdit, editRequest];
}

part of 'session_cubit.dart';

/// Who is signed in, and whether a sign-in request is running.
class SessionState extends Equatable {
  const SessionState({this.session, this.isBusy = false});

  /// The signed-in session, or `null` when nobody is signed in.
  final Session? session;

  /// True while a sign-in request is in flight.
  final bool isBusy;

  bool get isSignedIn => session != null;
  bool get isChild => session is ChildSession;

  /// The adult account, or `null` on a child device.
  PersonalSession? get personal {
    final current = session;
    return current is PersonalSession ? current : null;
  }

  SessionState copyWith({Session? Function()? session, bool? isBusy}) {
    return SessionState(
      session: session != null ? session() : this.session,
      isBusy: isBusy ?? this.isBusy,
    );
  }

  @override
  List<Object?> get props => [session, isBusy];
}

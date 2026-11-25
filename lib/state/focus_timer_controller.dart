import 'dart:async';

import 'package:flutter/foundation.dart';

/// Runs the focus-session countdown.
///
/// The end time is stored rather than counting ticks, so the timer stays
/// accurate even if frames are skipped.
class FocusTimerController extends ChangeNotifier {
  Duration _fullLength = const Duration(minutes: 25);
  Duration _remaining = const Duration(minutes: 25);
  DateTime? _endsAt;
  Timer? _ticker;

  /// Called once when a session reaches zero.
  VoidCallback? onCompleted;

  bool get isRunning => _endsAt != null;
  int get remainingSeconds => (_remaining.inMilliseconds / 1000).ceil();
  int get fullSeconds => _fullLength.inSeconds;

  /// Paused part-way through (shows "Resume session").
  bool get isPaused => !isRunning && remainingSeconds > 0 && remainingSeconds < fullSeconds;

  /// Shows the reset button whenever the timer isn't at its starting value.
  bool get canReset => remainingSeconds != fullSeconds;

  /// Sets a new session length and resets the countdown.
  void setLength(int minutes) {
    _cancelTicker();
    _endsAt = null;
    _fullLength = Duration(minutes: minutes);
    _remaining = _fullLength;
    notifyListeners();
  }

  void toggle() {
    if (isRunning) {
      _pause();
    } else {
      _start();
    }
  }

  void reset() {
    _cancelTicker();
    _endsAt = null;
    _remaining = _fullLength;
    notifyListeners();
  }

  void _start() {
    if (_remaining <= Duration.zero) _remaining = _fullLength;
    _endsAt = DateTime.now().add(_remaining);
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    notifyListeners();
  }

  void _pause() {
    final endsAt = _endsAt;
    if (endsAt == null) return;
    _cancelTicker();
    _remaining = _clamp(endsAt.difference(DateTime.now()));
    _endsAt = null;
    notifyListeners();
  }

  void _tick() {
    final endsAt = _endsAt;
    if (endsAt == null) return;
    _remaining = _clamp(endsAt.difference(DateTime.now()));
    if (_remaining == Duration.zero) {
      _cancelTicker();
      _endsAt = null;
      notifyListeners();
      onCompleted?.call();
      return;
    }
    notifyListeners();
  }

  Duration _clamp(Duration value) => value.isNegative ? Duration.zero : value;

  void _cancelTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _cancelTicker();
    super.dispose();
  }
}

import '../../l10n/l10n.dart';

/// Password rules shared by sign-up and change-password, so both forms
/// accept and reject exactly the same passwords.
abstract final class PasswordValidation {
  static final _strength = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)');

  /// Validates a password the user is choosing.
  static String? newPassword(AppLocalizations l, String? value) {
    final password = value ?? '';
    if (password.isEmpty) return l.authPasswordEmpty;
    if (password.length < 6) return l.authPasswordShort;
    if (!_strength.hasMatch(password)) return l.authPasswordWeak;
    return null;
  }

  /// Validates the "confirm password" field against [password].
  static String? confirmation(AppLocalizations l, String? value, String password) {
    final confirmation = value ?? '';
    if (confirmation.isEmpty) return l.authConfirmEmpty;
    if (confirmation != password) return l.authPasswordMismatch;
    return null;
  }
}

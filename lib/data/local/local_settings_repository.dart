import 'package:flutter/material.dart' show ThemeMode;

import '../repositories/settings_repository.dart';
import 'local_store.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._store);

  final LocalStore _store;

  @override
  Future<ThemeMode> fetchThemeMode() async {
    final name = _store.read<String?>(StorageKeys.themeMode, (json) => json as String?);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.light,
    );
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) => _store.write(StorageKeys.themeMode, mode.name);

  @override
  Future<bool> fetchRemindersEnabled() async {
    return _store.read<bool?>(StorageKeys.reminders, (json) => json as bool?) ?? true;
  }

  @override
  Future<void> saveRemindersEnabled(bool enabled) => _store.write(StorageKeys.reminders, enabled);

  @override
  Future<bool> fetchFamilyEnabled(String email) async {
    return _owners().contains(email);
  }

  @override
  Future<void> saveFamilyEnabled(String email, bool enabled) {
    final owners = _owners()..remove(email);
    if (enabled) owners.add(email);
    return _store.write(StorageKeys.familyOwners, owners.toList());
  }

  Set<String> _owners() {
    return _store.read<Set<String>>(
          StorageKeys.familyOwners,
          (json) => (json! as List<dynamic>).cast<String>().toSet(),
        ) ??
        <String>{};
  }
}

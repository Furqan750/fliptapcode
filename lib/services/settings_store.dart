/// Where small settings (like the vibration switch) are kept.
/// This is a separate, tiny interface on purpose (Interface Segregation):
/// a screen that only needs settings should not see attempt methods.
abstract class SettingsStore {
  /// The saved value for [key], or null if nothing was saved yet.
  Future<String?> getSetting(String key);

  /// Saves [value] under [key], replacing an older value.
  Future<void> setSetting(String key, String value);
}

/// Set once in main() (or in a test's setUp) before any screen is shown.
late SettingsStore settingsStore;

/// Keeps settings in a Map. Used by the tests; nothing is saved to disk.
class InMemorySettingsStore implements SettingsStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> getSetting(String key) async => _values[key];

  @override
  Future<void> setSetting(String key, String value) async {
    _values[key] = value;
  }
}

import 'package:flutter_test/flutter_test.dart';

import 'package:fliptapcode/services/settings_store.dart';

void main() {
  test('InMemorySettingsStore returns null for an unknown key', () async {
    expect(await InMemorySettingsStore().getSetting('vibration'), isNull);
  });

  test('it saves a value and replaces it', () async {
    final store = InMemorySettingsStore();
    await store.setSetting('vibration', '0');
    expect(await store.getSetting('vibration'), '0');
    await store.setSetting('vibration', '1');
    expect(await store.getSetting('vibration'), '1');
  });

  test('different keys do not mix', () async {
    final store = InMemorySettingsStore();
    await store.setSetting('a', '1');
    await store.setSetting('b', '2');
    expect(await store.getSetting('a'), '1');
    expect(await store.getSetting('b'), '2');
  });
}

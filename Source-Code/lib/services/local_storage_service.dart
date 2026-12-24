/// Abstract offline-first storage contract.
/// SharedPreferences implementation will be wired after Flutter scaffolding.
abstract class LocalStorageService {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<void> remove(String key);
  Future<void> clear();
}

/// Default in-memory storage stub used for scaffolding and unit tests.
class InMemoryLocalStorageService implements LocalStorageService {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<String?> readString(String key) async => _store[key];

  @override
  Future<void> writeString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}

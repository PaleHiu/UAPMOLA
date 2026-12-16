class LocalJsonStorage {
  LocalJsonStorage({String? storageDirectory});

  String? _cachedJson;

  Future<String?> readJson() async => _cachedJson;

  Future<void> writeJson(String content) async {
    _cachedJson = content;
  }
}

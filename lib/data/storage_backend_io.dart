import 'dart:io';

/// Backend penyimpanan file JSON lokal untuk platform dengan dukungan dart:io.
class LocalJsonStorage {
  LocalJsonStorage({String? storageDirectory})
      : _storageDirectory = storageDirectory;

  final String? _storageDirectory;

  File _resolveFile() {
    final basePath = _resolveBasePath();
    final dir = Directory('$basePath${Platform.pathSeparator}uap_mobile');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return File('${dir.path}${Platform.pathSeparator}products_v1.json');
  }

  String _resolveBasePath() {
    if (_storageDirectory != null && _storageDirectory.trim().isNotEmpty) {
      return _storageDirectory.trim();
    }
    if (Platform.isWindows) {
      final localAppData = Platform.environment['LOCALAPPDATA'];
      if (localAppData != null && localAppData.trim().isNotEmpty) {
        return localAppData;
      }
    }
    return Directory.systemTemp.path;
  }

  Future<String?> readJson() async {
    try {
      final file = _resolveFile();
      if (!await file.exists()) {
        return null;
      }
      return await file.readAsString();
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJson(String content) async {
    final file = _resolveFile();
    await file.writeAsString(content, flush: true);
  }
}

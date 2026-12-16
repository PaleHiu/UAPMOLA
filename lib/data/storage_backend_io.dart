import 'dart:io';

/// Backend penyimpanan file JSON lokal untuk platform dengan dukungan dart:io.
class LocalJsonStorage {
  LocalJsonStorage({this.storageDirectory});

  final String? storageDirectory;

  File _resolveFile() {
    final basePath = _resolveBasePath();
    final dir = Directory('$basePath${Platform.pathSeparator}uap_mobile');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return File('${dir.path}${Platform.pathSeparator}products_v1.json');
  }

  String _resolveBasePath() {
    if (storageDirectory != null && storageDirectory!.trim().isNotEmpty) {
      return storageDirectory!.trim();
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
      if (!file.existsSync()) {
        return null;
      }
      return file.readAsStringSync();
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJson(String content) async {
    final file = _resolveFile();
    file.writeAsStringSync(content, flush: true);
  }
}

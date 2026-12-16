import 'dart:io';

import 'package:flutter/services.dart';

/// Layanan pemilihan dan penyalinan file gambar lokal pada Android dan Windows.
class LocalImageService {
  LocalImageService({this.storageDirectory});

  static const MethodChannel _channel = MethodChannel(
    'com.example.uap_mobile/image_picker',
  );

  final String? storageDirectory;

  bool get isLocalUploadSupported => Platform.isAndroid || Platform.isWindows;

  Directory _resolveImagesDirectory() {
    final basePath = _resolveBasePath();
    final dir = Directory(
      '$basePath${Platform.pathSeparator}uap_mobile${Platform.pathSeparator}images',
    );
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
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

  String _extractExtension(String path) {
    final fileName = path.split(Platform.pathSeparator).last;
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex <= 0 || dotIndex >= fileName.length - 1) {
      return 'jpg';
    }
    final ext = fileName.substring(dotIndex + 1).toLowerCase();
    const allowed = {'png', 'jpg', 'jpeg', 'webp', 'bmp', 'gif'};
    return allowed.contains(ext) ? ext : 'jpg';
  }

  Future<String?> pickAndSaveLocalImage() async {
    if (Platform.isAndroid) {
      return _channel.invokeMethod<String>('pickImage');
    }

    if (Platform.isWindows) {
      final result = await Process.run(
        'powershell',
        [
          '-NoProfile',
          '-STA',
          '-Command',
          'Add-Type -AssemblyName System.Windows.Forms; '
              '\$dialog = New-Object System.Windows.Forms.OpenFileDialog; '
              "\$dialog.Title = 'Pilih Gambar Produk'; "
              "\$dialog.Filter = 'File Gambar (*.png;*.jpg;*.jpeg;*.webp;*.bmp)|*.png;*.jpg;*.jpeg;*.webp;*.bmp'; "
              'if (\$dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { '
              'Write-Output \$dialog.FileName }',
        ],
      );
      if (result.exitCode != 0) {
        return null;
      }
      final selectedPath = result.stdout.toString().trim();
      if (selectedPath.isEmpty) {
        return null;
      }
      return saveLocalImageFromPath(selectedPath);
    }

    return null;
  }

  Future<String?> saveLocalImageFromPath(String sourcePath) async {
    final trimmed = sourcePath.trim();
    if (trimmed.isEmpty) return null;

    final sourceFile = File(trimmed);
    if (!sourceFile.existsSync()) {
      return null;
    }

    final imagesDir = _resolveImagesDirectory();
    final ext = _extractExtension(trimmed);
    final fileName = 'img_${DateTime.now().microsecondsSinceEpoch}.$ext';
    final destination = File(
      '${imagesDir.path}${Platform.pathSeparator}$fileName',
    );
    sourceFile.copySync(destination.path);
    return destination.path;
  }
}

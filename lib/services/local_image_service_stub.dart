/// Layanan pemilihan dan penyimpanan file gambar lokal pada platform tanpa dart:io.
class LocalImageService {
  LocalImageService({String? storageDirectory});

  bool get isLocalUploadSupported => false;

  Future<String?> pickAndSaveLocalImage() async => null;

  Future<String?> saveLocalImageFromPath(String sourcePath) async => null;
}

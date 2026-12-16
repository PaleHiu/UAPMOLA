import 'dart:io';

import 'package:flutter/widgets.dart';

/// Builder gambar untuk file lokal pada sistem berkas perangkat.
Widget? buildLocalFileImage(
  String path, {
  double? width,
  double? height,
  required BoxFit fit,
  required ImageErrorWidgetBuilder errorBuilder,
}) {
  final file = File(path);
  if (!file.existsSync()) {
    return null;
  }
  return Image.file(
    file,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: errorBuilder,
  );
}

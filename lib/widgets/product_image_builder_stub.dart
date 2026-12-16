import 'package:flutter/widgets.dart';

/// Builder fallback untuk platform tanpa dukungan dart:io (seperti Web).
Widget? buildLocalFileImage(
  String path, {
  double? width,
  double? height,
  required BoxFit fit,
  required ImageErrorWidgetBuilder errorBuilder,
}) =>
    null;

import 'package:flutter/material.dart';

/// Widget gambar produk yang mendukung URL jaringan DummyJSON, aset, dan fallback aman.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackLabel,
  });

  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String? fallbackLabel;

  bool get _isNetworkUrl {
    final lower = imagePath.trim().toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  Widget _buildFallback(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return _ImageFallback(
      width: width,
      height: height,
      label: fallbackLabel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmedPath = imagePath.trim();
    final colorScheme = Theme.of(context).colorScheme;
    Widget content;

    if (trimmedPath.isEmpty) {
      content = _ImageFallback(
        width: width,
        height: height,
        label: fallbackLabel,
      );
    } else if (_isNetworkUrl) {
      content = Image.network(
        trimmedPath,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return Container(
            width: width,
            height: height,
            color: colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: _buildFallback,
      );
    } else {
      content = Image.asset(
        trimmedPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: _buildFallback,
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }
    return content;
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback({
    this.width,
    this.height,
    this.label,
  });

  final double? width;
  final double? height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: width,
      height: height,
      color: colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: (width != null && width! <= 100) ? 28 : 44,
            color: colorScheme.onSurfaceVariant,
          ),
          if (label != null && label!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

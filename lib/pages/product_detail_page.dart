import 'package:flutter/material.dart';

import '../models/product.dart';
import '../widgets/product_image.dart';

/// Halaman detail produk Material 3 dengan toggle favorit, aksi CRUD, dan pemilih jumlah keranjang.
class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({
    super.key,
    required this.product,
    this.initialFavorite = false,
    this.onFavoriteChanged,
    this.onEditPressed,
    this.onDeleteConfirmed,
  });

  final Product product;
  final bool initialFavorite;
  final ValueChanged<bool>? onFavoriteChanged;
  final Future<Product?> Function(Product currentProduct)? onEditPressed;
  final Future<void> Function(Product currentProduct)? onDeleteConfirmed;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late Product _product;
  late bool _isFavorite;
  int _quantity = 1;

  int get _maxQuantity => _product.stock > 0 ? _product.stock : 1;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _isFavorite = widget.initialFavorite;
  }

  @override
  void didUpdateWidget(covariant ProductDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product != widget.product) {
      _product = widget.product;
    }
    if (oldWidget.initialFavorite != widget.initialFavorite) {
      _isFavorite = widget.initialFavorite;
    }
    if (oldWidget.product.id != widget.product.id || _quantity > _maxQuantity) {
      _quantity = _quantity.clamp(1, _maxQuantity);
    }
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    widget.onFavoriteChanged?.call(_isFavorite);
  }

  Future<void> _handleEdit() async {
    final onEditPressed = widget.onEditPressed;
    if (onEditPressed == null) return;

    final updated = await onEditPressed(_product);
    if (!mounted || updated == null) return;

    setState(() {
      _product = updated;
      _quantity = _quantity.clamp(1, _maxQuantity);
    });
  }

  Future<void> _handleDelete() async {
    final onDeleteConfirmed = widget.onDeleteConfirmed;
    if (onDeleteConfirmed == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogColorScheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Hapus Produk'),
          content: Text(
            'Apakah Anda yakin ingin menghapus "${_product.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: dialogColorScheme.error,
                foregroundColor: dialogColorScheme.onError,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await onDeleteConfirmed(_product);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _decrementQuantity() {
    if (_quantity <= 1) return;
    setState(() {
      _quantity--;
    });
  }

  void _incrementQuantity() {
    if (_quantity >= _maxQuantity) return;
    setState(() {
      _quantity++;
    });
  }

  void _addToCart() {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            '${_product.name} (${_quantity}x) ditambahkan ke keranjang.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final product = _product;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            onPressed: _toggleFavorite,
            tooltip: _isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? colorScheme.error : null,
            ),
          ),
          if (widget.onEditPressed != null)
            IconButton(
              onPressed: _handleEdit,
              tooltip: 'Ubah produk',
              icon: const Icon(Icons.edit_outlined),
            ),
          if (widget.onDeleteConfirmed != null)
            IconButton(
              onPressed: _handleDelete,
              tooltip: 'Hapus produk',
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProductImageCard(
              imagePath: product.imagePath,
              productName: product.name,
            ),
            const SizedBox(height: 16),
            _StockBadge(stock: product.stock),
            const SizedBox(height: 12),
            Text(
              product.name,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.formattedPrice,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Deskripsi',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            if (product.specs.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Spesifikasi',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: product.specs
                    .map(
                      (spec) => Chip(
                        label: Text(spec),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        side: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _BottomCartBar(
        quantity: _quantity,
        maxQuantity: _maxQuantity,
        onDecrement: _decrementQuantity,
        onIncrement: _incrementQuantity,
        onAddToCart: _addToCart,
      ),
    );
  }
}

class _ProductImageCard extends StatelessWidget {
  const _ProductImageCard({
    required this.imagePath,
    required this.productName,
  });

  final String imagePath;
  final String productName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 260,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: ProductImage(
        imagePath: imagePath,
        width: double.infinity,
        height: 260,
        fit: BoxFit.cover,
        fallbackLabel: productName,
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.stock});

  final int stock;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isOutOfStock = stock <= 0;
    final foregroundColor =
        isOutOfStock ? colorScheme.error : colorScheme.onSurfaceVariant;
    final borderColor =
        isOutOfStock ? colorScheme.error : colorScheme.outlineVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 16,
            color: foregroundColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Stok: $stock',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomCartBar extends StatelessWidget {
  const _BottomCartBar({
    required this.quantity,
    required this.maxQuantity,
    required this.onDecrement,
    required this.onIncrement,
    required this.onAddToCart,
  });

  final int quantity;
  final int maxQuantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colorScheme.surfaceContainerLow,
      elevation: 4,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Flexible(
                flex: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: quantity > 1 ? onDecrement : null,
                        icon: const Icon(Icons.remove),
                        tooltip: 'Kurangi jumlah',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '$quantity',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: quantity < maxQuantity ? onIncrement : null,
                        icon: const Icon(Icons.add),
                        tooltip: 'Tambah jumlah',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onAddToCart,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text(
                    'Tambah ke Keranjang',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

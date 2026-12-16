import 'package:flutter/material.dart';

import '../data/product_data.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';

/// Halaman katalog produk dengan fitur CRUD manual penuh dan ListView.builder.
class ProductListPage extends StatefulWidget {
  const ProductListPage({
    super.key,
    this.storageService,
  });

  final ProductStorageService? storageService;

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _favoriteIds = <String>{};

  late final ProductStorageService _storageService;
  List<Product> _products = <Product>[];
  bool _isLoading = true;
  String? _loadError;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _storageService = widget.storageService ?? ProductStorageService();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final loaded = await _storageService.loadProducts();
      if (!mounted) return;
      setState(() {
        _products = loaded;
        _isLoading = false;
        _loadError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError =
            'Gagal memuat data dari DummyJSON API. Periksa koneksi internet Anda.';
        _isLoading = false;
      });
    }
  }

  Future<void> _persistProducts() async {
    await _storageService.saveProducts(_products);
  }

  List<Product> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _products;
    }
    return _products.where((product) {
      return product.name.toLowerCase().contains(query);
    }).toList();
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(message),
        ),
      );
  }

  void _toggleFavorite(String productId, [bool? forceValue]) {
    setState(() {
      final shouldFavorite = forceValue ?? !_favoriteIds.contains(productId);
      if (shouldFavorite) {
        _favoriteIds.add(productId);
      } else {
        _favoriteIds.remove(productId);
      }
    });
  }

  Future<void> _createProduct() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final created = await Navigator.of(context).push<Product>(
      MaterialPageRoute<Product>(
        builder: (context) => ProductFormPage(
          storageService: _storageService,
        ),
      ),
    );
    if (created == null) return;

    setState(() {
      _products = <Product>[created, ..._products];
      _loadError = null;
    });
    await _persistProducts();
    _showFeedback('${created.name} ditambahkan ke katalog.');
  }

  Future<Product?> _editProduct(Product product) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final updated = await Navigator.of(context).push<Product>(
      MaterialPageRoute<Product>(
        builder: (context) => ProductFormPage(
          initialProduct: product,
          storageService: _storageService,
        ),
      ),
    );
    if (updated == null) return null;

    setState(() {
      _products = _products
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
    });
    await _persistProducts();
    _showFeedback('${updated.name} berhasil diperbarui.');
    return updated;
  }

  Future<void> _deleteProduct(Product product) async {
    setState(() {
      _products = _products.where((item) => item.id != product.id).toList();
      _favoriteIds.remove(product.id);
    });
    await _persistProducts();
    _showFeedback('${product.name} dihapus dari katalog.');
  }

  Future<void> _confirmAndDeleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteProduct(product);
    }
  }

  Future<void> _resetToDefaults() async {
    try {
      final defaults = await _storageService.resetToDefaults();
      if (!mounted) return;
      setState(() {
        _products = defaults;
        _loadError = null;
        _favoriteIds.clear();
        _searchController.clear();
        _searchQuery = '';
      });
      _showFeedback('Data produk dikembalikan ke default.');
    } catch (_) {
      _showFeedback(
        'Gagal memuat ulang data DummyJSON API. Periksa koneksi internet.',
      );
    }
  }

  Future<void> _confirmResetToDefaults() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset ke Data Default'),
        content: const Text(
          'Kembalikan daftar produk ke data default dari dummy JSON? Perubahan CRUD saat ini akan ditimpa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _resetToDefaults();
    }
  }

  Future<void> _openProductDetail(Product product) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => ProductDetailPage(
          product: product,
          initialFavorite: _favoriteIds.contains(product.id),
          onFavoriteChanged: (isFav) => _toggleFavorite(product.id, isFav),
          onEditPressed: _editProduct,
          onDeleteConfirmed: _deleteProduct,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final items = _filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Produk'),
        actions: [
          IconButton(
            tooltip: 'Reset ke default',
            icon: const Icon(Icons.restart_alt),
            onPressed: _isLoading
                ? null
                : (_products.isEmpty
                    ? _resetToDefaults
                    : _confirmResetToDefaults),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar: Icon(
                Icons.favorite,
                size: 16,
                color: colorScheme.primary,
              ),
              label: Text('${_favoriteIds.length}'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createProduct,
        tooltip: 'Tambah produk',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: _buildBody(colorScheme, items),
      ),
    );
  }

  Widget _buildBody(ColorScheme colorScheme, List<Product> items) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null && _products.isEmpty) {
      return _ApiErrorState(
        message: _loadError!,
        onRetryPressed: _loadProducts,
        onAddPressed: _createProduct,
      );
    }
    if (_products.isEmpty) {
      return _EmptyCatalogState(
        onAddPressed: _createProduct,
        onResetPressed: _resetToDefaults,
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Cari nama produk...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor:
                  colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Menampilkan ${items.length} produk',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Produk tidak ditemukan',
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final product = items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ProductCard(
                        product: product,
                        isFavorite: _favoriteIds.contains(product.id),
                        onTap: () => _openProductDetail(product),
                        onFavoriteToggle: () => _toggleFavorite(product.id),
                        onEdit: () => _editProduct(product),
                        onDelete: () => _confirmAndDeleteProduct(product),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _CatalogStatusView extends StatelessWidget {
  const _CatalogStatusView({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.actions,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: iconColor,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: actions,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCatalogState extends StatelessWidget {
  const _EmptyCatalogState({
    required this.onAddPressed,
    required this.onResetPressed,
  });

  final VoidCallback onAddPressed;
  final VoidCallback onResetPressed;

  @override
  Widget build(BuildContext context) {
    return _CatalogStatusView(
      icon: Icons.inventory_2_outlined,
      iconColor: Theme.of(context).colorScheme.primary,
      title: 'Belum ada produk',
      message:
          'Tambahkan data produk secara manual melalui tombol di bawah atau tombol +.',
      actions: [
        FilledButton.icon(
          onPressed: onAddPressed,
          icon: const Icon(Icons.add),
          label: const Text('Tambah Produk'),
        ),
        OutlinedButton.icon(
          onPressed: onResetPressed,
          icon: const Icon(Icons.restart_alt),
          label: const Text('Muat Data Default'),
        ),
      ],
    );
  }
}

class _ApiErrorState extends StatelessWidget {
  const _ApiErrorState({
    required this.message,
    required this.onRetryPressed,
    required this.onAddPressed,
  });

  final String message;
  final VoidCallback onRetryPressed;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return _CatalogStatusView(
      icon: Icons.wifi_off_rounded,
      iconColor: Theme.of(context).colorScheme.error,
      title: 'Gagal terhubung ke server',
      message: message,
      actions: [
        FilledButton.icon(
          onPressed: onRetryPressed,
          icon: const Icon(Icons.refresh),
          label: const Text('Coba Lagi'),
        ),
        OutlinedButton.icon(
          onPressed: onAddPressed,
          icon: const Icon(Icons.add),
          label: const Text('Tambah Produk'),
        ),
      ],
    );
  }
}

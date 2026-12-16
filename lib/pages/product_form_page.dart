import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/product_data.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';

/// Halaman form untuk menambah produk baru atau mengubah data produk yang ada.
class ProductFormPage extends StatefulWidget {
  const ProductFormPage({
    super.key,
    this.initialProduct,
    this.storageService,
  });

  final Product? initialProduct;
  final ProductStorageService? storageService;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final ProductStorageService _storageService =
      widget.storageService ?? ProductStorageService();

  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _specsController;

  String _selectedImagePath = '';
  bool _isRandomizingImage = false;
  bool _isSubmitting = false;

  bool get _isEditing => widget.initialProduct != null;

  @override
  void initState() {
    super.initState();
    final product = widget.initialProduct;
    if (_isEditing) {
      _selectedImagePath = product!.imagePath;
    } else {
      _pickRandomImage();
    }
    _nameController = TextEditingController(text: product?.name ?? '');
    _priceController = TextEditingController(
      text: product != null ? product.price.toString() : '',
    );
    _stockController = TextEditingController(
      text: product != null ? product.stock.toString() : '',
    );
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _specsController = TextEditingController(
      text: product != null ? product.specs.join(', ') : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    _specsController.dispose();
    super.dispose();
  }

  String? _validateRequiredText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi';
    }
    return null;
  }

  String? _validatePrice(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Harga wajib diisi';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) {
      return 'Harga harus berupa bilangan bulat > 0';
    }
    return null;
  }

  String? _validateStock(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Stok wajib diisi';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0) {
      return 'Stok harus berupa bilangan bulat >= 0';
    }
    return null;
  }

  List<String> _parseSpecs(String raw) {
    return raw
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  InputDecoration _buildDecoration({
    required String labelText,
    String? hintText,
    String? helperText,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      prefixText: prefixText,
      border: const OutlineInputBorder(),
      alignLabelWithHint: true,
    );
  }

  Future<void> _pickRandomImage() async {
    if (_isRandomizingImage) return;

    setState(() {
      _isRandomizingImage = true;
    });

    try {
      final picked = await _storageService.pickRandomApiImage(
        excludePath: _selectedImagePath,
      );
      if (mounted && picked.trim().isNotEmpty) {
        setState(() {
          _selectedImagePath = picked.trim();
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text(
                'Gagal mengambil gambar dari DummyJSON API. Periksa koneksi internet.',
              ),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRandomizingImage = false;
        });
      }
    }
  }

  Future<void> _submitForm() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    _isSubmitting = true;
    try {
      var imagePath = _selectedImagePath.trim();
      if (imagePath.isEmpty) {
        try {
          imagePath = (await _storageService.pickRandomApiImage()).trim();
        } catch (_) {
          imagePath = '';
        }
      }
      if (!mounted) return;

      final product = Product(
        id: widget.initialProduct?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        price: int.parse(_priceController.text.trim()),
        imagePath: imagePath,
        description: _descriptionController.text.trim(),
        stock: int.parse(_stockController.text.trim()),
        specs: _parseSpecs(_specsController.text),
      );

      Navigator.of(context).pop<Product>(product);
    } finally {
      _isSubmitting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Produk' : 'Tambah Produk'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Gambar Produk',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                  child: (_isRandomizingImage && _selectedImagePath.isEmpty)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            width: double.infinity,
                            height: 160,
                            color: colorScheme.surfaceContainerHighest,
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(),
                          ),
                        )
                      : ProductImage(
                          imagePath: _selectedImagePath,
                          width: double.infinity,
                          height: 160,
                          borderRadius: BorderRadius.circular(15),
                          fallbackLabel: 'Pratinjau Gambar',
                        ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonalIcon(
                    onPressed: _isRandomizingImage ? null : _pickRandomImage,
                    icon: const Icon(Icons.shuffle),
                    label: const Text('Acak Gambar'),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Gambar diambil acak dari DummyJSON API',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: _buildDecoration(
                    labelText: 'Nama Produk',
                    hintText: 'Contoh: Headphone Nirkabel Pro',
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      _validateRequiredText(value, 'Nama produk'),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        decoration: _buildDecoration(
                          labelText: 'Harga',
                          hintText: '1299000',
                          prefixText: 'Rp ',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                        validator: _validatePrice,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        decoration: _buildDecoration(
                          labelText: 'Stok',
                          hintText: '10',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                        validator: _validateStock,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: _buildDecoration(
                    labelText: 'Deskripsi',
                    hintText: 'Jelaskan fitur utama dan kondisi produk...',
                  ),
                  minLines: 3,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) =>
                      _validateRequiredText(value, 'Deskripsi'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _specsController,
                  decoration: _buildDecoration(
                    labelText: 'Spesifikasi (Pisahkan dengan koma)',
                    hintText: 'Contoh: USB-C, Garansi 1 Tahun, Bluetooth 5.3',
                  ),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submitForm,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(
                    _isEditing ? 'Simpan Perubahan' : 'Simpan Produk',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

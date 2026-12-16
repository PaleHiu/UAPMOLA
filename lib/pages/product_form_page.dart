import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../services/local_image_service.dart';
import '../widgets/product_image.dart';

/// Halaman form untuk menambah produk baru atau mengubah data produk yang ada.
class ProductFormPage extends StatefulWidget {
  const ProductFormPage({
    super.key,
    this.initialProduct,
    this.onPickLocalImage,
  });

  final Product? initialProduct;
  final Future<String?> Function()? onPickLocalImage;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final LocalImageService _localImageService = LocalImageService();

  late final TextEditingController _imagePathController;
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _specsController;

  bool _isPickingImage = false;

  bool get _isEditing => widget.initialProduct != null;

  @override
  void initState() {
    super.initState();
    final product = widget.initialProduct;
    _imagePathController = TextEditingController(text: product?.imagePath ?? '');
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
    _imagePathController.dispose();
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

  String? _validateImagePath(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      final uri = Uri.tryParse(trimmed);
      if (uri == null || !uri.hasAuthority || uri.host.trim().isEmpty) {
        return 'URL gambar http(s) tidak valid';
      }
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

  void _selectImagePath(String path) {
    _imagePathController.value = TextEditingValue(
      text: path,
      selection: TextSelection.collapsed(offset: path.length),
    );
  }

  void _showSnackBar(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handlePickLocalImage() async {
    if (_isPickingImage) return;

    final picker = widget.onPickLocalImage;
    if (picker == null && !_localImageService.isLocalUploadSupported) {
      _showSnackBar(
        'Upload file lokal tersedia di Android/Windows. '
        'Isi URL atau path gambar secara manual.',
      );
      return;
    }

    setState(() {
      _isPickingImage = true;
    });

    try {
      final pickedPath =
          await (picker ?? _localImageService.pickAndSaveLocalImage)();
      if (!mounted) return;

      final trimmed = pickedPath?.trim() ?? '';
      if (trimmed.isNotEmpty) {
        _selectImagePath(trimmed);
      }
    } on PlatformException catch (error) {
      if (!mounted) return;
      final message = error.message?.trim();
      _showSnackBar(
        (message != null && message.isNotEmpty)
            ? message
            : 'Gagal memilih gambar dari perangkat.',
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Gagal memproses gambar lokal. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _submitForm() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final product = Product(
      id: widget.initialProduct?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      price: int.parse(_priceController.text.trim()),
      imagePath: _imagePathController.text.trim(),
      description: _descriptionController.text.trim(),
      stock: int.parse(_stockController.text.trim()),
      specs: _parseSpecs(_specsController.text),
    );

    Navigator.of(context).pop<Product>(product);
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
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _imagePathController,
                  builder: (context, imageValue, _) {
                    final currentPath = imageValue.text.trim();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                          ),
                          child: ProductImage(
                            imagePath: currentPath,
                            width: double.infinity,
                            height: 160,
                            borderRadius: BorderRadius.circular(15),
                            fallbackLabel: 'Pratinjau Gambar',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: _isPickingImage
                                  ? null
                                  : _handlePickLocalImage,
                              icon: _isPickingImage
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.upload_file_outlined),
                              label: Text(
                                _isPickingImage
                                    ? 'Memilih...'
                                    : 'Upload Gambar Lokal',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed:
                                  (!_isPickingImage && currentPath.isNotEmpty)
                                      ? () => _selectImagePath('')
                                      : null,
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Hapus Gambar'),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _imagePathController,
                  decoration: _buildDecoration(
                    labelText: 'URL / Path Gambar (Opsional)',
                    hintText: 'https://... atau path file lokal',
                  ),
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  validator: _validateImagePath,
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

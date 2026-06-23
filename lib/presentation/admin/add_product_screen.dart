import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';

const _categories = [
  'Fashion',
  'Electronics',
  'Home',
  'Sports',
  'Beauty',
  'Books',
];

const _tagOptions = ['Featured', 'Sale', 'New', 'Trending'];

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key, this.editProduct});
  final Map<String, dynamic>? editProduct;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _oldPriceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _descCtrl;
  late String _selectedCategory;
  final Set<String> _selectedTags = {};

  XFile? _pickedImage;
  String? _imageUrl;
  bool _uploading = false;

  bool get _isEdit => widget.editProduct != null;

  @override
  void initState() {
    super.initState();
    final p = widget.editProduct;
    _nameCtrl = TextEditingController(text: p?['name'] as String? ?? '');
    _priceCtrl = TextEditingController(text: p?['price'] as String? ?? '');
    _oldPriceCtrl =
        TextEditingController(text: p?['oldPrice'] as String? ?? '');
    _stockCtrl = TextEditingController(text: p?['stock'] as String? ?? '');
    _descCtrl =
        TextEditingController(text: p?['description'] as String? ?? '');
    _selectedCategory = (p?['category'] as String?) ?? _categories.first;
    _imageUrl = p?['imageUrl'] as String?;

    final tags = p?['tags'] as List?;
    if (tags != null) _selectedTags.addAll(tags.cast<String>());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _oldPriceCtrl.dispose();
    _stockCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ── Image picking ──────────────────────────────────────────────────────────

  void _pickImage() {
    final picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                  color: context.borderColor,
                  borderRadius: BorderRadius.circular(2)),
            ),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.photo_library_outlined,
                    color: AppColors.accent),
              ),
              title: const Text('Choose from Gallery',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () async {
                Navigator.of(ctx).pop();
                final file = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 85,
                    maxWidth: 1080);
                if (file != null) _handlePicked(file);
              },
            ),
            ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.camera_alt_outlined,
                    color: AppColors.info),
              ),
              title: const Text('Take a Photo',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () async {
                Navigator.of(ctx).pop();
                final file = await picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 85,
                    maxWidth: 1080);
                if (file != null) _handlePicked(file);
              },
            ),
            if (_pickedImage != null || _imageUrl != null)
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.delete_outline,
                      color: AppColors.error),
                ),
                title: const Text('Remove Image',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.error)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  setState(() {
                    _pickedImage = null;
                    _imageUrl = null;
                  });
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePicked(XFile file) async {
    setState(() {
      _pickedImage = file;
      _imageUrl = null;
      _uploading = true;
    });
    final url = await _uploadToStorage(file);
    if (!mounted) return;
    setState(() {
      _imageUrl = url;
      _uploading = false;
    });
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Upload failed — check your connection'),
            backgroundColor: AppColors.error),
      );
    }
  }

  Future<String?> _uploadToStorage(XFile file) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final name = _nameCtrl.text.trim().replaceAll(' ', '_').toLowerCase();
      final ref = FirebaseStorage.instance
          .ref('products/${name}_$timestamp.jpg');
      final task = await ref.putFile(
        File(file.path),
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await task.ref.getDownloadURL();
    } catch (_) {
      return null;
    }
  }

  // ── Save ───────────────────────────────────────────────────────────────────

  void _save() {
    if (_uploading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait for the image to upload')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final result = {
      'name': _nameCtrl.text.trim(),
      'category': _selectedCategory,
      'price': _priceCtrl.text.trim(),
      'oldPrice': _oldPriceCtrl.text.trim(),
      'stock': _stockCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'tags': _selectedTags.toList(),
      'imageUrl': _imageUrl,
    };
    Navigator.of(context).pop(result);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(_isEdit
              ? 'Product updated successfully!'
              : 'Product added successfully!')),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Product' : 'Add Product'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Image picker ───────────────────────────────────────────────
              _label(context, 'Product Image'),
              const SizedBox(height: 10),
              _ImagePicker(
                pickedImage: _pickedImage,
                imageUrl: _imageUrl,
                uploading: _uploading,
                onTap: _pickImage,
              ),
              const SizedBox(height: 20),

              // ── Name ───────────────────────────────────────────────────────
              _label(context, 'Product Name *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameCtrl,
                decoration:
                    const InputDecoration(hintText: 'e.g. Air Runners Pro'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),

              // ── Category ───────────────────────────────────────────────────
              _label(context, 'Category *'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: context.surfaceVariantColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    dropdownColor: context.surfaceColor,
                    items: _categories
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c,
                                  style: TextStyle(
                                      color: context.textPrimaryColor)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedCategory = v);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Price row ──────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(context, 'Price (\$) *'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _priceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration:
                              const InputDecoration(hintText: 'e.g. 89.99'),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Required';
                            }
                            if (double.tryParse(v) == null) {
                              return 'Invalid';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(context, 'Original Price (\$)'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _oldPriceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration:
                              const InputDecoration(hintText: 'e.g. 129.99'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Stock ──────────────────────────────────────────────────────
              _label(context, 'Stock Quantity *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'e.g. 50'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (int.tryParse(v) == null) return 'Must be a whole number';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Description ────────────────────────────────────────────────
              _label(context, 'Description'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                    hintText: 'Product description...'),
              ),
              const SizedBox(height: 16),

              // ── Tags ───────────────────────────────────────────────────────
              _label(context, 'Tags'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: _tagOptions.map((tag) {
                  final selected = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    }),
                    selectedColor: AppColors.accent.withValues(alpha: 0.15),
                    checkmarkColor: AppColors.accent,
                    labelStyle: TextStyle(
                      color: selected
                          ? AppColors.accent
                          : context.textSecondaryColor,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _uploading ? null : _save,
                child: _uploading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          ),
                          SizedBox(width: 10),
                          Text('Uploading image...'),
                        ],
                      )
                    : Text(_isEdit ? 'Save Changes' : 'Add Product'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Text(
        text,
        style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: context.textSecondaryColor),
      );
}

// ── Image Picker Widget ────────────────────────────────────────────────────────

class _ImagePicker extends StatelessWidget {
  const _ImagePicker({
    required this.pickedImage,
    required this.imageUrl,
    required this.uploading,
    required this.onTap,
  });

  final XFile? pickedImage;
  final String? imageUrl;
  final bool uploading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasImage = pickedImage != null || imageUrl != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: hasImage
              ? Colors.transparent
              : context.surfaceVariantColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasImage ? AppColors.accent : context.borderColor,
            width: hasImage ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: uploading
            ? _buildUploading(context)
            : hasImage
                ? _buildPreview(context)
                : _buildEmpty(context),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add_photo_alternate_outlined,
                color: AppColors.accent, size: 28),
          ),
          const SizedBox(height: 12),
          Text('Tap to add product image',
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: context.textPrimaryColor)),
          const SizedBox(height: 4),
          Text('Gallery or Camera',
              style: TextStyle(
                  fontSize: 12, color: context.textSecondaryColor)),
        ],
      );

  Widget _buildPreview(BuildContext context) {
    Widget img;
    if (pickedImage != null) {
      img = Image.file(File(pickedImage!.path),
          fit: BoxFit.cover, width: double.infinity, height: double.infinity);
    } else {
      img = Image.network(imageUrl!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : _buildUploading(context),
          errorBuilder: (_, _, _) => _buildEmpty(context));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        img,
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_outlined, size: 13, color: Colors.white),
                SizedBox(width: 4),
                Text('Change',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploading(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
                strokeWidth: 3, color: AppColors.accent),
          ),
          const SizedBox(height: 12),
          Text('Uploading to Firebase...',
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: context.textSecondaryColor)),
        ],
      );
}

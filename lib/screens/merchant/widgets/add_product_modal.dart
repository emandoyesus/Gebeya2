import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_typography.dart';
import '../../../models/product.dart';
import '../../../providers/product_provider.dart';

class AddProductModal extends StatefulWidget {
  const AddProductModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const AddProductModal(),
    );
  }

  @override
  State<AddProductModal> createState() => _AddProductModalState();
}

class _AddProductModalState extends State<AddProductModal> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameAmharicController = TextEditingController();
  final _priceController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _selectedCategory = 'electronics';
  bool _isFeatured = false;
  bool _isSaving = false;

  final List<Map<String, String>> _categories = const [
    {'id': 'phones', 'name': 'Phones & Tablets (ስልኮች እና ታብሌቶች)'},
    {'id': 'electronics', 'name': 'Electronics (ኤሌክትሮኒክስ)'},
    {'id': 'vehicles', 'name': 'Vehicles & Auto (ተሽከርካሪ እና የመኪና)'},
    {'id': 'ethiopian_heritage', 'name': 'Ethiopian Goods (የሀበሻ ባህላዊ)'},
    {'id': 'fashion', 'name': 'Fashion & Wear (ፋሽንና አልባሳት)'},
    {'id': 'home', 'name': 'Home & Living (የቤት ዕቃዎች)'},
    {'id': 'beauty', 'name': 'Beauty & Spices (ቅመማቅመም እና ውበት)'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _nameAmharicController.dispose();
    _priceController.dispose();
    _originalPriceController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final price = double.parse(_priceController.text.trim());
      final origPrice = _originalPriceController.text.trim().isNotEmpty
          ? double.tryParse(_originalPriceController.text.trim())
          : null;

      final defaultImages = [
        _imageUrlController.text.trim().isNotEmpty
            ? _imageUrlController.text.trim()
            : 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=800&q=80',
      ];

      final newProduct = Product(
        id: 'gebeya_custom_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        nameAmharic: _nameAmharicController.text.trim().isNotEmpty
            ? _nameAmharicController.text.trim()
            : _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: price,
        originalPrice: origPrice,
        rating: 5.0,
        reviewCount: 1,
        category: _selectedCategory,
        isFeatured: _isFeatured,
        inStock: true,
        imageUrls: defaultImages,
        specifications: {
          'Source': 'Merchant Catalog',
          'Listed Date': 'Today',
        },
      );

      final success = await context.read<ProductProvider>().addProduct(newProduct);

      if (mounted) {
        setState(() => _isSaving = false);
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Published "${newProduct.name}" to your store.',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: AppColors.successOnLight,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not publish product. Check your connection and try again.',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: AppColors.errorOnLight,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Add product error: $e');
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save product. Check the price and required fields, then try again.',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: AppColors.errorOnLight,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeAccent = isDark ? AppColors.gold : AppColors.primary;
    final onActiveAccent = isDark ? AppColors.onGold : AppColors.goldLight;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: screenHeight * 0.92,
        ),
        child: Material(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.only(
              top: 16,
              left: 20,
              right: 20,
              bottom: bottomInset + 20,
            ),
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: activeAccent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_shopping_cart_rounded,
                        color: activeAccent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add New Product',
                            style: AppTypography.sectionHeading(context),
                          ),
                          Text(
                            'Add an item to your Gebeya store catalog',
                            style: AppTypography.metadata(context),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Form body
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product English Name
                    TextFormField(
                      controller: _nameController,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        labelText: 'Product Name (English)',
                        hintText: 'e.g. Premium Sidama Coffee',
                        prefixIcon: Icon(Icons.label_outline_rounded),
                        counterText: '',
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Enter a product name'
                          : null,
                    ),
                    const SizedBox(height: 12),

                    // Product Amharic Name
                    TextFormField(
                      controller: _nameAmharicController,
                      maxLength: 80,
                      decoration: const InputDecoration(
                        labelText: 'የምርት ስም (በአማርኛ)',
                        hintText: 'ምሳሌ፡ የሲዳማ ስፔሻሊቲ ቡና',
                        prefixIcon: Icon(Icons.translate_rounded),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Category dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Product Category',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: _categories.map((c) {
                        return DropdownMenuItem(
                          value: c['id']!,
                          child: Text(c['name']!),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedCategory = val);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Price and Original Price Row
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Price (ETB)',
                              hintText: 'e.g. 1850',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Enter a price';
                              }
                              final parsed = double.tryParse(val.trim());
                              if (parsed == null || parsed <= 0) {
                                return 'Enter a price greater than 0';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _originalPriceController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Original Price (Optional)',
                              hintText: 'e.g. 2200',
                              prefixIcon: Icon(Icons.discount_outlined),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return null;
                              final parsed = double.tryParse(val.trim());
                              if (parsed == null) {
                                return 'Enter a valid amount';
                              }
                              final salePrice = double.tryParse(_priceController.text.trim());
                              if (salePrice != null && parsed <= salePrice) {
                                return 'Must be higher than sale price';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Image URL
                    TextFormField(
                      controller: _imageUrlController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Image URL (Optional)',
                        hintText: 'https://images.unsplash.com/...',
                        helperText: 'Leave blank to use a default product photo',
                        prefixIcon: Icon(Icons.image_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      maxLength: 300,
                      decoration: const InputDecoration(
                        labelText: 'Product Description & Specs',
                        hintText: 'Detailed product features, materials, origin...',
                        prefixIcon: Icon(Icons.description_outlined),
                        counterText: '',
                      ),
                      validator: (val) => val == null || val.trim().isEmpty
                          ? 'Enter a product description'
                          : null,
                    ),
                    const SizedBox(height: 8),

                    // Featured toggle
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Mark as Featured & Trending',
                        style: AppTypography.cardTitle(
                          context,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Show this item in Featured & Trending on the home screen',
                        style: AppTypography.metadata(context),
                      ),
                      value: _isFeatured,
                      onChanged: (val) => setState(() => _isFeatured = val),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: activeAccent,
                foregroundColor: onActiveAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _isSaving ? null : _handleSubmit,
              icon: _isSaving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: onActiveAccent),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(_isSaving ? 'Publishing Product...' : 'Publish Product'),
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

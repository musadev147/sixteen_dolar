import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';
import '../models/clothing_item.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _colorController = TextEditingController();
  final _brandController = TextEditingController();
  final _fabricController = TextEditingController();
  
  String _category = 'Tops';
  String _season = 'All Season';
  File? _imageFile;
  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _colorController.dispose();
    _brandController.dispose();
    _fabricController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _imageFile = File(image.path);
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: $e'),
          backgroundColor: const Color(0xFFC81E1E),
        ),
      );
    }
  }

  void _saveItem() async {
    if (_isSaving) return;
    if (_formKey.currentState!.validate()) {
      if (_imageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please upload or select a clothing photo.'),
            backgroundColor: Color(0xFFC81E1E),
          ),
        );
        return;
      }

      setState(() {
        _isSaving = true;
      });

      try {
        final state = WardrobeProvider.of(context, listen: false);

        final newItem = ClothingItem(
          id: '',
          name: _nameController.text.trim(),
          category: _category,
          color: _colorController.text.trim(),
          season: _season,
          brand: _brandController.text.trim(),
          fabric: _fabricController.text.trim(),
          imageUrl: '',
        );

        await state.addItem(newItem, _imageFile!);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item added to your wardrobe!'),
              backgroundColor: MyStyleTheme.primaryPlum,
            ),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save item: $e'),
              backgroundColor: const Color(0xFFC81E1E),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyStyleTheme.backgroundIvory,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: MyStyleTheme.textInk),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Add New Item',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: MyStyleTheme.textInk,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(MyStyleTheme.screenPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Picker Box
                GestureDetector(
                  onTap: _isSaving ? null : _pickImage,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: MyStyleTheme.white,
                      borderRadius: BorderRadius.circular(MyStyleTheme.cardRadius),
                      border: Border.all(
                        color: MyStyleTheme.mutedSlate.withOpacity(0.2),
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _imageFile != null
                        ? Image.file(_imageFile!, fit: BoxFit.cover)
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.camera_alt_outlined,
                                size: 48,
                                color: MyStyleTheme.mutedSlate,
                              ),
                              const SizedBox(height: MyStyleTheme.spacingUnit),
                              Text(
                                'Tap to upload clothing photo',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: MyStyleTheme.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 3),

                // Name field
                _buildLabel('Item Name *'),
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSaving,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: const InputDecoration(
                    hintText: 'e.g., Silk Summer Blouse',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter item name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Category dropdown
                _buildLabel('Category *'),
                DropdownButtonFormField<String>(
                  value: _category,
                  dropdownColor: MyStyleTheme.white,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk, fontSize: 14),
                  decoration: const InputDecoration(),
                  items: ['Tops', 'Bottoms', 'Outerwear', 'Dresses', 'Footwear', 'Accessories']
                      .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: _isSaving
                      ? null
                      : (val) {
                          if (val != null) setState(() => _category = val);
                        },
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Color field
                _buildLabel('Color *'),
                TextFormField(
                  controller: _colorController,
                  enabled: !_isSaving,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: const InputDecoration(
                    hintText: 'e.g., Emerald Green',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a color';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Season dropdown
                _buildLabel('Season *'),
                DropdownButtonFormField<String>(
                  value: _season,
                  dropdownColor: MyStyleTheme.white,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk, fontSize: 14),
                  decoration: const InputDecoration(),
                  items: ['Summer', 'Winter', 'All Season']
                      .map((sea) => DropdownMenuItem(value: sea, child: Text(sea)))
                      .toList(),
                  onChanged: _isSaving
                      ? null
                      : (val) {
                          if (val != null) setState(() => _season = val);
                        },
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Brand
                _buildLabel('Brand (Optional)'),
                TextFormField(
                  controller: _brandController,
                  enabled: !_isSaving,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: const InputDecoration(
                    hintText: 'e.g., Levi\'s, Zara',
                  ),
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Fabric
                _buildLabel('Fabric (Optional)'),
                TextFormField(
                  controller: _fabricController,
                  enabled: !_isSaving,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: const InputDecoration(
                    hintText: 'e.g., 100% Organic Cotton',
                  ),
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 4),

                // Save button
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveItem,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: MyStyleTheme.white,
                          ),
                        )
                      : const Text('Save Item'),
                ),
                const SizedBox(height: MyStyleTheme.spacingUnit * 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: MyStyleTheme.textInk,
        ),
      ),
    );
  }
}

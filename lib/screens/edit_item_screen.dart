import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';
import '../models/clothing_item.dart';

class EditItemScreen extends StatefulWidget {
  const EditItemScreen({super.key});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _colorController;
  late TextEditingController _brandController;
  late TextEditingController _fabricController;
  
  late String _category;
  late String _season;
  late String _imageUrl;
  
  bool _initialized = false;
  bool _isSaving = false;
  late ClothingItem _item;
  File? _newImageFile;

  final ImagePicker _picker = ImagePicker();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _item = ModalRoute.of(context)!.settings.arguments as ClothingItem;
      _nameController = TextEditingController(text: _item.name);
      _colorController = TextEditingController(text: _item.color);
      _brandController = TextEditingController(text: _item.brand);
      _fabricController = TextEditingController(text: _item.fabric);
      _category = _item.category;
      _season = _item.season;
      _imageUrl = _item.imageUrl;
      _initialized = true;
    }
  }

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
          _newImageFile = File(image.path);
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
      setState(() {
        _isSaving = true;
      });

      try {
        final state = WardrobeProvider.of(context, listen: false);
        
        final updated = _item.copyWith(
          name: _nameController.text.trim(),
          category: _category,
          color: _colorController.text.trim(),
          season: _season,
          brand: _brandController.text.trim(),
          fabric: _fabricController.text.trim(),
          imageUrl: _imageUrl,
        );

        await state.updateItem(updated, _newImageFile);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Changes saved successfully!'),
              backgroundColor: MyStyleTheme.primaryPlum,
            ),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save changes: $e'),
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

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: MyStyleTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MyStyleTheme.cardRadius),
          ),
          title: Text(
            'Delete Item',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: MyStyleTheme.textInk,
            ),
          ),
          content: Text(
            'Are you sure you want to permanently delete "${_item.name}"?',
            style: GoogleFonts.inter(color: MyStyleTheme.textInk),
          ),
          actions: [
            TextButton(
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(color: MyStyleTheme.mutedSlate),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: Text(
                'Delete',
                style: GoogleFonts.inter(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                
                setState(() {
                  _isSaving = true;
                });
                
                try {
                  final state = WardrobeProvider.of(context, listen: false);
                  await state.removeItem(_item.id);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Item deleted successfully.'),
                        backgroundColor: MyStyleTheme.primaryPlum,
                      ),
                    );
                    Navigator.of(context).pop(); // pop edit screen
                    Navigator.of(context).pop(); // pop details screen
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to delete item: $e'),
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
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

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
          'Edit Clothing Item',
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
                // Image Box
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
                    child: _newImageFile != null
                        ? Image.file(_newImageFile!, fit: BoxFit.cover)
                        : _imageUrl.isNotEmpty
                            ? Image.network(_imageUrl, fit: BoxFit.cover)
                            : const Center(
                                child: Icon(
                                  Icons.camera_alt_outlined,
                                  size: 48,
                                  color: MyStyleTheme.mutedSlate,
                                ),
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
                _buildLabel('Brand'),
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
                _buildLabel('Fabric'),
                TextFormField(
                  controller: _fabricController,
                  enabled: !_isSaving,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: const InputDecoration(
                    hintText: 'e.g., 100% Organic Cotton',
                  ),
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 4),

                // Buttons: Save & Delete
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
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
                            : const Text('Save Changes'),
                      ),
                    ),
                    const SizedBox(width: MyStyleTheme.spacingUnit * 2),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving ? null : _confirmDelete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(MyStyleTheme.buttonRadius),
                          ),
                        ),
                        child: const Text('Delete Item'),
                      ),
                    ),
                  ],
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

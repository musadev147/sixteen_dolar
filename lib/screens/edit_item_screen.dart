import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
  late ClothingItem _item;

  // Preset of beautiful catalog image URLs for ease of demo/selection
  final List<String> _demoImages = [
    'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=500&auto=format&fit=crop&q=60',
    'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=500&auto=format&fit=crop&q=60',
    'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500&auto=format&fit=crop&q=60',
    'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=500&auto=format&fit=crop&q=60',
    'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=500&auto=format&fit=crop&q=60',
    'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&auto=format&fit=crop&q=60',
  ];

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

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final state = WardrobeProvider.of(context);
      
      final updated = _item.copyWith(
        name: _nameController.text,
        category: _category,
        color: _colorController.text,
        season: _season,
        brand: _brandController.text,
        fabric: _fabricController.text,
        imageUrl: _imageUrl,
      );

      state.updateItem(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Changes saved successfully!'),
          backgroundColor: MyStyleTheme.primaryPlum,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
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
                Navigator.of(context).pop();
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
              onPressed: () {
                final state = WardrobeProvider.of(context);
                state.removeItem(_item.id);
                // Pop dialog
                Navigator.of(context).pop();
                // Pop Edit Screen
                Navigator.of(context).pop();
                // Pop Details Screen (since item was deleted)
                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Item deleted successfully.'),
                    backgroundColor: MyStyleTheme.primaryPlum,
                  ),
                );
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
                  onTap: () {
                    _selectDemoImage(context);
                  },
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
                    child: _imageUrl.isNotEmpty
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
                  onChanged: (val) {
                    if (val != null) setState(() => _category = val);
                  },
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Color field
                _buildLabel('Color *'),
                TextFormField(
                  controller: _colorController,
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
                  onChanged: (val) {
                    if (val != null) setState(() => _season = val);
                  },
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Brand
                _buildLabel('Brand'),
                TextFormField(
                  controller: _brandController,
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: const InputDecoration(
                    hintText: 'e.g., Levi\'s, COS, Zara',
                  ),
                ),

                const SizedBox(height: MyStyleTheme.spacingUnit * 2),

                // Fabric
                _buildLabel('Fabric'),
                TextFormField(
                  controller: _fabricController,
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
                        onPressed: _saveItem,
                        child: const Text('Save Changes'),
                      ),
                    ),
                    const SizedBox(width: MyStyleTheme.spacingUnit * 2),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _confirmDelete,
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

  void _selectDemoImage(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: MyStyleTheme.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(MyStyleTheme.cardRadius)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(MyStyleTheme.screenPadding),
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select a Style Photo',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: MyStyleTheme.textInk,
                ),
              ),
              const SizedBox(height: MyStyleTheme.spacingUnit * 2),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: MyStyleTheme.spacingUnit,
                    mainAxisSpacing: MyStyleTheme.spacingUnit,
                  ),
                  itemCount: _demoImages.length,
                  itemBuilder: (context, index) {
                    final url = _demoImages[index];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _imageUrl = url;
                        });
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _imageUrl == url 
                                ? MyStyleTheme.primaryPlum 
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.network(url, fit: BoxFit.cover),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme.dart';
import '../models/clothing_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Tops',
    'Bottoms',
    'Outerwear',
    'Dresses',
    'Footwear',
    'Accessories'
  ];

  @override
  Widget build(BuildContext context) {
    final state = WardrobeProvider.of(context);
    final allItems = state.items;

    // Filter items based on search query and category chip
    final filteredItems = allItems.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.brand.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.color.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesCategory = _selectedCategory == 'All' || item.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      backgroundColor: MyStyleTheme.backgroundIvory,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section (Greeting and Profile Icon)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MyStyleTheme.screenPadding,
                vertical: MyStyleTheme.spacingUnit * 2,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My Wardrobe',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _showLogoutDialog(context);
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: MyStyleTheme.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: MyStyleTheme.textInk.withOpacity(0.04),
                            blurRadius: 10,
                          )
                        ],
                        border: Border.all(
                          color: MyStyleTheme.primaryPlum.withOpacity(0.1),
                          width: 1.5,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.person_outline,
                          color: MyStyleTheme.primaryPlum,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MyStyleTheme.screenPadding),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: MyStyleTheme.textInk.withOpacity(0.03),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  style: GoogleFonts.inter(color: MyStyleTheme.textInk),
                  decoration: InputDecoration(
                    hintText: 'Search clothes...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: MyStyleTheme.mutedSlate,
                      size: 20,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),

            const SizedBox(height: MyStyleTheme.spacingUnit * 2),

            // Category filter chips
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: MyStyleTheme.screenPadding),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: MyStyleTheme.spacingUnit),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(category),
                      labelStyle: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected ? MyStyleTheme.white : MyStyleTheme.textInk,
                      ),
                      backgroundColor: MyStyleTheme.white,
                      selectedColor: MyStyleTheme.primaryPlum,
                      checkmarkColor: MyStyleTheme.white,
                      showCheckmark: false,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected
                              ? MyStyleTheme.primaryPlum
                              : MyStyleTheme.mutedSlate.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: MyStyleTheme.spacingUnit * 2),

            // Main Content Area
            Expanded(
              child: filteredItems.isEmpty
                  ? _buildEmptyState(context, allItems.isEmpty)
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MyStyleTheme.screenPadding,
                        vertical: MyStyleTheme.spacingUnit,
                      ),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: MyStyleTheme.spacingUnit * 2,
                        mainAxisSpacing: MyStyleTheme.spacingUnit * 2,
                      ),
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return _buildClothingCard(context, item);
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/add-item');
        },
        tooltip: 'Add new clothing item',
        child: const Icon(Icons.add, size: 24),
      ),
    );
  }

  Widget _buildClothingCard(BuildContext context, ClothingItem item) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed('/details', arguments: item);
      },
      child: Container(
        decoration: BoxDecoration(
          color: MyStyleTheme.white,
          borderRadius: BorderRadius.circular(MyStyleTheme.cardRadius),
          boxShadow: [
            BoxShadow(
              color: MyStyleTheme.textInk.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      item.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: MyStyleTheme.primaryPlum.withOpacity(0.05),
                          child: const Icon(
                            Icons.checkroom,
                            color: MyStyleTheme.primaryPlum,
                            size: 40,
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: MyStyleTheme.backgroundIvory,
                          child: const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: MyStyleTheme.primaryPlum,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: MyStyleTheme.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.category,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: MyStyleTheme.primaryPlum,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(MyStyleTheme.spacingUnit * 1.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: MyStyleTheme.textInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.color,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: MyStyleTheme.mutedSlate,
                        ),
                      ),
                      if (item.brand.isNotEmpty)
                        Text(
                          item.brand,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: MyStyleTheme.primaryPlum.withOpacity(0.7),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 8. Empty Wardrobe Screen Content
  Widget _buildEmptyState(BuildContext context, bool isWardrobeEmpty) {
    final title = isWardrobeEmpty ? 'Your wardrobe is empty' : 'No items match your filter';
    final subtitle = isWardrobeEmpty ? 'Add your first item' : 'Try searching another keyword';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MyStyleTheme.screenPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Minimalist icon representing empty hanger/wardrobe
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: MyStyleTheme.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: MyStyleTheme.textInk.withOpacity(0.02),
                    blurRadius: 15,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.checkroom_outlined,
                  size: 48,
                  color: MyStyleTheme.mutedSlate,
                ),
              ),
            ),
            const SizedBox(height: MyStyleTheme.spacingUnit * 3),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: MyStyleTheme.textInk,
              ),
            ),
            const SizedBox(height: MyStyleTheme.spacingUnit),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: MyStyleTheme.mutedSlate,
              ),
            ),
            if (isWardrobeEmpty) ...[
              const SizedBox(height: MyStyleTheme.spacingUnit * 3),
              SizedBox(
                width: 160,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/add-item');
                  },
                  child: const Text('Add Clothing'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: MyStyleTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MyStyleTheme.cardRadius),
          ),
          title: Text(
            'Sign Out',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: MyStyleTheme.textInk,
            ),
          ),
          content: Text(
            'Are you sure you want to sign out of MyStyle?',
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
                'Sign Out',
                style: GoogleFonts.inter(
                  color: MyStyleTheme.primaryPlum,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('/login');
                }
              },
            ),
          ],
        );
      },
    );
  }
}

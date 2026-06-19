import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../models/clothing_item.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Retrieve the item passed from route arguments
    final item = ModalRoute.of(context)!.settings.arguments as ClothingItem;
    final state = WardrobeProvider.of(context);
    
    // Find the latest version of this item from state (in case it was edited)
    final currentItem = state.items.firstWhere(
      (element) => element.id == item.id,
      orElse: () => item,
    );

    return Scaffold(
      backgroundColor: MyStyleTheme.backgroundIvory,
      body: CustomScrollView(
        slivers: [
          // Elegant Hero Image App Bar
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            backgroundColor: MyStyleTheme.primaryPlum,
            elevation: 0,
            leading: CircleAvatar(
              backgroundColor: MyStyleTheme.white.withOpacity(0.8),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: MyStyleTheme.textInk),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'item-image-${currentItem.id}',
                child: Image.network(
                  currentItem.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: MyStyleTheme.primaryPlum.withOpacity(0.1),
                      child: const Icon(
                        Icons.checkroom,
                        color: MyStyleTheme.primaryPlum,
                        size: 80,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Details List
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(MyStyleTheme.screenPadding * 1.5),
              decoration: const BoxDecoration(
                color: MyStyleTheme.backgroundIvory,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(MyStyleTheme.cardRadius),
                  topRight: Radius.circular(MyStyleTheme.cardRadius),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title / Name
                  Text(
                    currentItem.name,
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: MyStyleTheme.textInk,
                    ),
                  ),
                  const SizedBox(height: MyStyleTheme.spacingUnit),
                  
                  // Category pill label
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: MyStyleTheme.primaryPlum.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      currentItem.category,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: MyStyleTheme.primaryPlum,
                      ),
                    ),
                  ),

                  const SizedBox(height: MyStyleTheme.spacingUnit * 3),

                  // Metadata properties list in card format
                  Container(
                    padding: const EdgeInsets.all(MyStyleTheme.screenPadding),
                    decoration: BoxDecoration(
                      color: MyStyleTheme.white,
                      borderRadius: BorderRadius.circular(MyStyleTheme.cardRadius),
                      boxShadow: [
                        BoxShadow(
                          color: MyStyleTheme.textInk.withOpacity(0.02),
                          blurRadius: 15,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow('Color', currentItem.color, Icons.palette_outlined),
                        const Divider(height: 24, thickness: 0.5),
                        _buildDetailRow('Season', currentItem.season, Icons.wb_sunny_outlined),
                        const Divider(height: 24, thickness: 0.5),
                        _buildDetailRow(
                          'Brand',
                          currentItem.brand.isNotEmpty ? currentItem.brand : 'Not Specified',
                          Icons.sell_outlined,
                        ),
                        const Divider(height: 24, thickness: 0.5),
                        _buildDetailRow(
                          'Fabric',
                          currentItem.fabric.isNotEmpty ? currentItem.fabric : 'Not Specified',
                          Icons.texture_outlined,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: MyStyleTheme.spacingUnit * 4),

                  // Action Buttons (Edit & Delete)
                  Row(
                    children: [
                      // Edit Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushNamed('/edit-item', arguments: currentItem);
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit Item'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: MyStyleTheme.primaryPlum,
                            side: const BorderSide(color: MyStyleTheme.primaryPlum),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(MyStyleTheme.buttonRadius),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: MyStyleTheme.spacingUnit * 2),
                      
                      // Delete Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _confirmDelete(context, state, currentItem);
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Delete'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(MyStyleTheme.buttonRadius),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: MyStyleTheme.spacingUnit * 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: MyStyleTheme.mutedSlate),
        const SizedBox(width: 12),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: MyStyleTheme.mutedSlate,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: MyStyleTheme.textInk,
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WardrobeState state, ClothingItem item) {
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
            'Are you sure you want to permanently delete "${item.name}"?',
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
                Navigator.of(dialogContext).pop(); // pop dialog
                
                // Show loading spinner
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(
                      color: MyStyleTheme.primaryPlum,
                    ),
                  ),
                );

                try {
                  await state.removeItem(item.id);
                  if (context.mounted) {
                    Navigator.of(context).pop(); // pop loading spinner
                    Navigator.of(context).pop(); // pop details screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Item deleted successfully.'),
                        backgroundColor: MyStyleTheme.primaryPlum,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.of(context).pop(); // pop loading spinner
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to delete item: $e'),
                        backgroundColor: const Color(0xFFC81E1E),
                      ),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }
}

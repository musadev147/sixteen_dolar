import 'package:flutter/material.dart';

class ClothingItem {
  final String id;
  final String name;
  final String category; // Tops, Bottoms, Outerwear, Dresses, Footwear, Accessories
  final String color;
  final String season; // Summer, Winter, All Season
  final String brand;
  final String fabric;
  final String imageUrl;

  ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    required this.season,
    required this.brand,
    required this.fabric,
    required this.imageUrl,
  });

  ClothingItem copyWith({
    String? id,
    String? name,
    String? category,
    String? color,
    String? season,
    String? brand,
    String? fabric,
    String? imageUrl,
  }) {
    return ClothingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      season: season ?? this.season,
      brand: brand ?? this.brand,
      fabric: fabric ?? this.fabric,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

class WardrobeState extends ChangeNotifier {
  final List<ClothingItem> _items = [
    ClothingItem(
      id: '1',
      name: 'Classic Linen Shirt',
      category: 'Tops',
      color: 'Off-White',
      season: 'Summer',
      brand: 'Zara',
      fabric: '100% Linen',
      imageUrl: 'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=500&auto=format&fit=crop&q=60',
    ),
    ClothingItem(
      id: '2',
      name: 'Slim Fit Denim Jeans',
      category: 'Bottoms',
      color: 'Indigo Blue',
      season: 'All Season',
      brand: 'Levi\'s',
      fabric: 'Cotton Denim',
      imageUrl: 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=500&auto=format&fit=crop&q=60',
    ),
    ClothingItem(
      id: '3',
      name: 'Tailored Trench Coat',
      category: 'Outerwear',
      color: 'Beige Camel',
      season: 'Winter',
      brand: 'Burberry',
      fabric: 'Gabardine Cotton',
      imageUrl: 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500&auto=format&fit=crop&q=60',
    ),
    ClothingItem(
      id: '4',
      name: 'Minimalist Little Black Dress',
      category: 'Dresses',
      color: 'Jet Black',
      season: 'All Season',
      brand: 'COS',
      fabric: 'Crepe Silk',
      imageUrl: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=500&auto=format&fit=crop&q=60',
    ),
    ClothingItem(
      id: '5',
      name: 'Classic Leather Loafers',
      category: 'Footwear',
      color: 'Chestnut Brown',
      season: 'All Season',
      brand: 'G.H. Bass',
      fabric: 'Full Grain Leather',
      imageUrl: 'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=500&auto=format&fit=crop&q=60',
    ),
    ClothingItem(
      id: '6',
      name: 'Gold Mesh Wristwatch',
      category: 'Accessories',
      color: 'Gold',
      season: 'All Season',
      brand: 'Daniel Wellington',
      fabric: 'Stainless Steel',
      imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&auto=format&fit=crop&q=60',
    ),
  ];

  List<ClothingItem> get items => List.unmodifiable(_items);

  void addItem(ClothingItem item) {
    _items.add(item);
    notifyListeners();
  }

  void updateItem(ClothingItem updatedItem) {
    final index = _items.indexWhere((item) => item.id == updatedItem.id);
    if (index != -1) {
      _items[index] = updatedItem;
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}

// InheritedWidget provider for WardrobeState to share throughout the widget tree
class WardrobeProvider extends InheritedNotifier<WardrobeState> {
  const WardrobeProvider({
    super.key,
    required WardrobeState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static WardrobeState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<WardrobeProvider>();
    assert(provider != null, 'No WardrobeProvider found in context');
    return provider!.notifier!;
  }
}

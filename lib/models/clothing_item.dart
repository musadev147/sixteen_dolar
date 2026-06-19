import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:provider/provider.dart';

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

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'color': color,
      'season': season,
      'brand': brand,
      'fabric': fabric,
      'imageUrl': imageUrl,
    };
  }

  factory ClothingItem.fromMap(String id, Map<String, dynamic> map) {
    return ClothingItem(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      color: map['color'] ?? '',
      season: map['season'] ?? '',
      brand: map['brand'] ?? '',
      fabric: map['fabric'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}

class WardrobeState extends ChangeNotifier {
  List<ClothingItem> _items = [];
  StreamSubscription<QuerySnapshot>? _itemsSubscription;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  WardrobeState() {
    _auth.authStateChanges().listen((User? user) {
      if (user == null) {
        _clearSubscription();
      } else {
        _initSubscription(user.uid);
      }
    });
  }

  List<ClothingItem> get items => List.unmodifiable(_items);

  void _initSubscription(String uid) {
    _itemsSubscription?.cancel();
    _itemsSubscription = _firestore
        .collection('users')
        .doc(uid)
        .collection('items')
        .snapshots()
        .listen((snapshot) {
      _items = snapshot.docs.map((doc) {
        return ClothingItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
      notifyListeners();
    }, onError: (error) {
      debugPrint('Error listening to wardrobe items: $error');
    });
  }

  void _clearSubscription() {
    _itemsSubscription?.cancel();
    _itemsSubscription = null;
    _items = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _itemsSubscription?.cancel();
    super.dispose();
  }

  // Generate a new document reference with automatic ID
  DocumentReference _getItemDocRef(String uid, [String? id]) {
    final col = _firestore.collection('users').doc(uid).collection('items');
    if (id == null) {
      return col.doc();
    }
    return col.doc(id);
  }

  // Upload image to Firebase Storage
  Future<String> _uploadImage(String uid, String itemId, File file) async {
    final ref = _storage.ref().child('users').child(uid).child('wardrobe').child('$itemId.jpg');
    final uploadTask = await ref.putFile(file);
    return await uploadTask.ref.getDownloadURL();
  }

  // Delete image from Firebase Storage
  Future<void> _deleteImage(String uid, String itemId) async {
    try {
      final ref = _storage.ref().child('users').child(uid).child('wardrobe').child('$itemId.jpg');
      await ref.delete();
    } catch (e) {
      debugPrint('Error deleting image from Storage: $e');
    }
  }

  Future<void> addItem(ClothingItem item, File imageFile) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No authenticated user');

    final docRef = _getItemDocRef(user.uid);
    final itemId = docRef.id;

    final downloadUrl = await _uploadImage(user.uid, itemId, imageFile);
    final newItem = item.copyWith(id: itemId, imageUrl: downloadUrl);

    await docRef.set(newItem.toMap());
  }

  Future<void> updateItem(ClothingItem updatedItem, File? newImageFile) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No authenticated user');

    String imageUrl = updatedItem.imageUrl;
    if (newImageFile != null) {
      // Upload new image (this overwrites or we can upload and delete)
      imageUrl = await _uploadImage(user.uid, updatedItem.id, newImageFile);
    }

    final finalItem = updatedItem.copyWith(imageUrl: imageUrl);
    final docRef = _getItemDocRef(user.uid, updatedItem.id);
    await docRef.update(finalItem.toMap());
  }

  Future<void> removeItem(String id) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No authenticated user');

    // Delete image first
    await _deleteImage(user.uid, id);

    // Delete Firestore doc
    final docRef = _getItemDocRef(user.uid, id);
    await docRef.delete();
  }
}

// Helper class matching the previous InheritedNotifier interface to minimize code changes
class WardrobeProvider {
  static WardrobeState of(BuildContext context, {bool listen = true}) {
    return Provider.of<WardrobeState>(context, listen: listen);
  }
}

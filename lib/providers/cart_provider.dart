
import 'package:crudapp/models/cart_items.dart';
import 'package:crudapp/models/products.dart';
import 'package:flutter/material.dart';

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => _items;

  // Total quantity of all products
  int get totalItems {
    return _items.values.fold(
      0,
      (sum, item) => sum + item.quantity,
    );
  }

  // Total cart price
  double get totalPrice {
    return _items.values.fold(
      0,
      (sum, item) => sum + item.totalPrice,
    );
  }

  // Add product
  void addToCart(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }

    notifyListeners();
  }

  // Remove product
  void removeFromCart(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // Increase quantity
  void increaseQuantity(int productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity++;
      notifyListeners();
    }
  }

  // Decrease quantity
  void decreaseQuantity(int productId) {
    if (_items.containsKey(productId)) {
      if (_items[productId]!.quantity > 1) {
        _items[productId]!.quantity--;
      } else {
        _items.remove(productId);
      }

      notifyListeners();
    }
  }

  // Clear cart
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

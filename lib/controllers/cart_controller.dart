import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:avodha_ecom_app/models/cart_model.dart';
import 'package:avodha_ecom_app/models/product_model.dart';
import 'package:avodha_ecom_app/services/database_service.dart';

class CartController extends ChangeNotifier {
  List<CartItem> _cartItems = [];
  bool _isLoading = false;

  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  
  double get totalAmount {
    return _cartItems.fold<double>(0.0, (total, item) => total + item.totalPrice);
  }

  CartController() {
    loadCart();
  }

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    
    _cartItems = DatabaseService.cartBox.values.toList();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    // Check if product already in cart
    final existingIndex = _cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      // Update quantity
      _cartItems[existingIndex].quantity += quantity;
      await DatabaseService.cartBox.putAt(existingIndex, _cartItems[existingIndex]);
    } else {
      // Add new item
      final newItem = CartItem(product: product, quantity: quantity);
      _cartItems.add(newItem);
      await DatabaseService.cartBox.add(newItem);
    }

    notifyListeners();
  }

  Future<void> updateQuantity(int index, int newQuantity) async {
    if (index >= 0 && index < _cartItems.length) {
      if (newQuantity > 0) {
        _cartItems[index].quantity = newQuantity;
        await DatabaseService.cartBox.putAt(index, _cartItems[index]);
      } else {
        await removeFromCart(index);
      }
      notifyListeners();
    }
  }

  Future<void> removeFromCart(int index) async {
    if (index >= 0 && index < _cartItems.length) {
      await DatabaseService.cartBox.deleteAt(index);
      _cartItems.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> clearCart() async {
    await DatabaseService.cartBox.clear();
    _cartItems.clear();
    notifyListeners();
  }

  bool isInCart(Product product) {
    return _cartItems.any((item) => item.product.id == product.id);
  }

  int getCartCount() {
    return _cartItems.fold<int>(0, (total, item) => total + item.quantity);
  }
}
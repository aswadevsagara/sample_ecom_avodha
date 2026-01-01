import 'package:avodha_ecom_app/models/cart_model.dart';
import 'package:avodha_ecom_app/models/order_model.dart';
import 'package:avodha_ecom_app/services/database_service.dart';
import 'package:flutter/material.dart';

class OrderController extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  OrderController() {
    loadOrders();
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));
    
    _orders = DatabaseService.orderBox.values.toList();
    _orders.sort((a, b) => b.date.compareTo(a.date));
    
    _isLoading = false;
    notifyListeners();
  }

  Future<Order> createOrder({
    required List<CartItem> cartItems,
    required String shippingAddress,
    required String paymentMethod,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final orderItems = cartItems.map((cartItem) {
      return OrderItem(
        product: cartItem.product,
        quantity: cartItem.quantity,
        price: cartItem.product.price,
      );
    }).toList();

    final totalAmount = orderItems.fold<double>(
      0.0,
      (total, item) => total + (item.price * item.quantity),
    );

    final newOrder = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      items: orderItems,
      totalAmount: totalAmount,
      shippingAddress: shippingAddress,
      paymentMethod: paymentMethod,
    );

    await DatabaseService.orderBox.add(newOrder);
    _orders.insert(0, newOrder);
    
    _isLoading = false;
    notifyListeners();
    
    return newOrder;
  }
}
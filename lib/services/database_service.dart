import 'package:hive/hive.dart';
import 'package:avodha_ecom_app/models/user_model.dart';
import 'package:avodha_ecom_app/models/product_model.dart';
import 'package:avodha_ecom_app/models/cart_model.dart';
import 'package:avodha_ecom_app/models/order_model.dart';

class DatabaseService {
  static late Box<User> userBox;
  static late Box<Product> productBox;
  static late Box<CartItem> cartBox;
  static late Box<Order> orderBox;

  static Future<void> init() async {
    userBox = await Hive.openBox<User>('users');
    productBox = await Hive.openBox<Product>('products');
    cartBox = await Hive.openBox<CartItem>('cart');
    orderBox = await Hive.openBox<Order>('orders');
  }

  static Future<void> clearAll() async {
    await userBox.clear();
    await productBox.clear();
    await cartBox.clear();
    await orderBox.clear();
  }
}
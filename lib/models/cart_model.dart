import 'package:hive/hive.dart';
import 'product_model.dart';



@HiveType(typeId: 3)
class CartItem {
  @HiveField(0)
  final Product product;
  
  @HiveField(1)
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product.fromJson(map['product']),
      quantity: map['quantity'] ?? 1,
    );
  }
}
import 'package:hive/hive.dart';
import 'product_model.dart';



@HiveType(typeId: 4)
class Order {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final DateTime date;
  
  @HiveField(2)
  final List<OrderItem> items;
  
  @HiveField(3)
  final double totalAmount;
  
  @HiveField(4)
  final String status;
  
  @HiveField(5)
  final String shippingAddress;
  
  @HiveField(6)
  final String paymentMethod;

  Order({
    required this.id,
    required this.date,
    required this.items,
    required this.totalAmount,
    this.status = 'Processing',
    required this.shippingAddress,
    this.paymentMethod = 'Cash on Delivery',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      items: List<OrderItem>.from(
        (map['items'] as List).map((x) => OrderItem.fromMap(x)),
      ),
      totalAmount: map['totalAmount'] is double ? map['totalAmount'] : (map['totalAmount'] as num).toDouble(),
      status: map['status'] ?? 'Processing',
      shippingAddress: map['shippingAddress'] ?? '',
      paymentMethod: map['paymentMethod'] ?? 'Cash on Delivery',
    );
  }
}

@HiveType(typeId: 5)
class OrderItem {
  @HiveField(0)
  final Product product;
  
  @HiveField(1)
  final int quantity;
  
  @HiveField(2)
  final double price;

  OrderItem({
    required this.product,
    required this.quantity,
    required this.price,
  });

  double get total => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'price': price,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      product: Product.fromJson(map['product']),
      quantity: map['quantity'] is int ? map['quantity'] : (map['quantity'] as num).toInt(),
      price: map['price'] is double ? map['price'] : (map['price'] as num).toDouble(),
    );
  }
}
import 'package:hive/hive.dart';
import 'package:avodha_ecom_app/models/user_model.dart';
import 'package:avodha_ecom_app/models/product_model.dart';
import 'package:avodha_ecom_app/models/cart_model.dart';
import 'package:avodha_ecom_app/models/order_model.dart';

// User Adapter
class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    final fields = reader.readMap();
    return User(
      id: fields['id'] as String,
      name: fields['name'] as String,
      email: fields['email'] as String,
      password: fields['password'] as String,
      phone: fields['phone'] as String? ?? '',
      address: fields['address'] as String? ?? '',
      joinedDate: DateTime.parse(fields['joinedDate'] as String),
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer.writeMap({
      'id': obj.id,
      'name': obj.name,
      'email': obj.email,
      'password': obj.password,
      'phone': obj.phone,
      'address': obj.address,
      'joinedDate': obj.joinedDate.toIso8601String(),
    });
  }
}

// Product Adapter
class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 1;

  @override
  Product read(BinaryReader reader) {
    final fields = reader.readMap();
    final ratingMap = fields['rating'] as Map;
    
    return Product(
      id: fields['id'] as int,
      title: fields['title'] as String,
      price: (fields['price'] as num).toDouble(),
      description: fields['description'] as String,
      category: fields['category'] as String,
      image: fields['image'] as String,
      rating: Rating(
        rate: (ratingMap['rate'] as num).toDouble(),
        count: ratingMap['count'] as int,
      ),
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer.writeMap({
      'id': obj.id,
      'title': obj.title,
      'price': obj.price,
      'description': obj.description,
      'category': obj.category,
      'image': obj.image,
      'rating': {
        'rate': obj.rating.rate,
        'count': obj.rating.count,
      },
    });
  }
}

// Rating Adapter
class RatingAdapter extends TypeAdapter<Rating> {
  @override
  final int typeId = 2;

  @override
  Rating read(BinaryReader reader) {
    final fields = reader.readMap();
    return Rating(
      rate: (fields['rate'] as num).toDouble(),
      count: fields['count'] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Rating obj) {
    writer.writeMap({
      'rate': obj.rate,
      'count': obj.count,
    });
  }
}

// CartItem Adapter
class CartItemAdapter extends TypeAdapter<CartItem> {
  @override
  final int typeId = 3;

  @override
  CartItem read(BinaryReader reader) {
    final fields = reader.readMap();
    final productMap = fields['product'] as Map;
    final ratingMap = productMap['rating'] as Map;
    
    final product = Product(
      id: productMap['id'] as int,
      title: productMap['title'] as String,
      price: (productMap['price'] as num).toDouble(),
      description: productMap['description'] as String,
      category: productMap['category'] as String,
      image: productMap['image'] as String,
      rating: Rating(
        rate: (ratingMap['rate'] as num).toDouble(),
        count: ratingMap['count'] as int,
      ),
    );
    
    return CartItem(
      product: product,
      quantity: fields['quantity'] as int,
    );
  }

  @override
  void write(BinaryWriter writer, CartItem obj) {
    writer.writeMap({
      'product': {
        'id': obj.product.id,
        'title': obj.product.title,
        'price': obj.product.price,
        'description': obj.product.description,
        'category': obj.product.category,
        'image': obj.product.image,
        'rating': {
          'rate': obj.product.rating.rate,
          'count': obj.product.rating.count,
        },
      },
      'quantity': obj.quantity,
    });
  }
}

// Order Adapter
class OrderAdapter extends TypeAdapter<Order> {
  @override
  final int typeId = 4;

  @override
  Order read(BinaryReader reader) {
    final fields = reader.readMap();
    final itemsList = fields['items'] as List;
    
    final orderItems = itemsList.map((itemMap) {
      final productMap = itemMap['product'] as Map;
      final ratingMap = productMap['rating'] as Map;
      
      final product = Product(
        id: productMap['id'] as int,
        title: productMap['title'] as String,
        price: (productMap['price'] as num).toDouble(),
        description: productMap['description'] as String,
        category: productMap['category'] as String,
        image: productMap['image'] as String,
        rating: Rating(
          rate: (ratingMap['rate'] as num).toDouble(),
          count: ratingMap['count'] as int,
        ),
      );
      
      return OrderItem(
        product: product,
        quantity: itemMap['quantity'] as int,
        price: (itemMap['price'] as num).toDouble(),
      );
    }).toList();
    
    return Order(
      id: fields['id'] as String,
      date: DateTime.parse(fields['date'] as String),
      items: orderItems,
      totalAmount: (fields['totalAmount'] as num).toDouble(),
      status: fields['status'] as String? ?? 'Processing',
      shippingAddress: fields['shippingAddress'] as String,
      paymentMethod: fields['paymentMethod'] as String? ?? 'Cash on Delivery',
    );
  }

  @override
  void write(BinaryWriter writer, Order obj) {
    final itemsList = obj.items.map((item) {
      return {
        'product': {
          'id': item.product.id,
          'title': item.product.title,
          'price': item.product.price,
          'description': item.product.description,
          'category': item.product.category,
          'image': item.product.image,
          'rating': {
            'rate': item.product.rating.rate,
            'count': item.product.rating.count,
          },
        },
        'quantity': item.quantity,
        'price': item.price,
      };
    }).toList();
    
    writer.writeMap({
      'id': obj.id,
      'date': obj.date.toIso8601String(),
      'items': itemsList,
      'totalAmount': obj.totalAmount,
      'status': obj.status,
      'shippingAddress': obj.shippingAddress,
      'paymentMethod': obj.paymentMethod,
    });
  }
}

// OrderItem Adapter
class OrderItemAdapter extends TypeAdapter<OrderItem> {
  @override
  final int typeId = 5;

  @override
  OrderItem read(BinaryReader reader) {
    final fields = reader.readMap();
    final productMap = fields['product'] as Map;
    final ratingMap = productMap['rating'] as Map;
    
    final product = Product(
      id: productMap['id'] as int,
      title: productMap['title'] as String,
      price: (productMap['price'] as num).toDouble(),
      description: productMap['description'] as String,
      category: productMap['category'] as String,
      image: productMap['image'] as String,
      rating: Rating(
        rate: (ratingMap['rate'] as num).toDouble(),
        count: ratingMap['count'] as int,
      ),
    );
    
    return OrderItem(
      product: product,
      quantity: fields['quantity'] as int,
      price: (fields['price'] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, OrderItem obj) {
    writer.writeMap({
      'product': {
        'id': obj.product.id,
        'title': obj.product.title,
        'price': obj.product.price,
        'description': obj.product.description,
        'category': obj.product.category,
        'image': obj.product.image,
        'rating': {
          'rate': obj.product.rating.rate,
          'count': obj.product.rating.count,
        },
      },
      'quantity': obj.quantity,
      'price': obj.price,
    });
  }
}
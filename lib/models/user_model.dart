import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class User {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String name;
  
  @HiveField(2)
  final String email;
  
  @HiveField(3)
  final String password;
  
  @HiveField(4)
  String phone;
  
  @HiveField(5)
  String address;
  
  @HiveField(6)
  final DateTime joinedDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.phone = '',
    this.address = '',
    required this.joinedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'address': address,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      joinedDate: DateTime.parse(map['joinedDate']),
    );
  }
}
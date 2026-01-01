import 'package:flutter/material.dart';
import 'package:avodha_ecom_app/models/product_model.dart';
import 'package:avodha_ecom_app/services/api_service.dart';
import 'package:avodha_ecom_app/services/database_service.dart';

class ProductController extends ChangeNotifier {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  List<String> _categories = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String _error = '';
  String _selectedCategory = 'All';

  List<Product> get products => _filteredProducts;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String get error => _error;
  String get selectedCategory => _selectedCategory;

  List<Product> get featuredProducts {
    if (_products.isEmpty) {
      print('No products available for featured');
      return [];
    }
    
    print('Total products: ${_products.length}');
    
    // Show top rated products (rating > 3.5) or first 5 if none meet criteria
    final featured = _products.where((product) {
      return product.rating.rate > 3.5;
    }).toList();
    
    print('Products with rating > 3.5: ${featured.length}');
    
    if (featured.isNotEmpty) {
      // Take up to 5 featured products
      final result = featured.length > 5 ? featured.sublist(0, 5) : featured;
      print('Returning ${result.length} featured products');
      return result;
    } else {
      // If no products with rating > 3.5, show first 5 products
      print('No high-rated products, showing first 5 products');
      return _products.length > 5 ? _products.sublist(0, 5) : _products;
    }
  }

  ProductController() {
    loadProducts();
  }

  Future<void> loadProducts() async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      print('Loading products...');
      
      // Try to load from cache first
      if (DatabaseService.productBox.isNotEmpty) {
        _products = DatabaseService.productBox.values.toList();
        print('Loaded ${_products.length} products from cache');
      } else {
        // Load from API
        print('Loading from API...');
        _products = await ApiService.getProducts();
        print('Loaded ${_products.length} products from API');
        
        // Cache products
        print('Caching products...');
        for (var product in _products) {
          await DatabaseService.productBox.add(product);
        }
        print('Products cached successfully');
      }

      // Load categories
      print('Loading categories...');
      _categories = await ApiService.getCategories();
      _categories.insert(0, 'All');
      print('Loaded ${_categories.length} categories');
      
      _filteredProducts = List.from(_products);
      _hasLoaded = true;
      
      // Debug: Print all products with ratings
      print('\n=== ALL PRODUCTS WITH RATINGS ===');
      for (var product in _products) {
        print('${product.title}: Rating ${product.rating.rate} (${product.rating.count} reviews)');
      }
      print('==============================\n');
      
    } catch (e) {
      _error = 'Failed to load products: $e';
      print('Error loading products: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    
    if (category == 'All') {
      _filteredProducts = List.from(_products);
    } else {
      _filteredProducts = _products
          .where((product) => product.category.toLowerCase() == category.toLowerCase())
          .toList();
    }
    
    notifyListeners();
  }

  Future<void> searchProducts(String query) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (query.isEmpty) {
        _filteredProducts = List.from(_products);
      } else {
        _filteredProducts = await ApiService.searchProducts(query);
      }
      _error = '';
    } catch (e) {
      _error = 'Search failed: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Product? getProductById(int id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }
}
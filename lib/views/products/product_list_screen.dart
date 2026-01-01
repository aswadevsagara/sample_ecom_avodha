import 'package:avodha_ecom_app/controllers/cart_controller.dart';
import 'package:avodha_ecom_app/controllers/product_controller.dart';
import 'package:avodha_ecom_app/views/cart/cart_screen.dart';
import 'package:avodha_ecom_app/views/products/product_detail_screen.dart';
import 'package:avodha_ecom_app/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProductListScreen extends StatefulWidget {
  final String category;

  const ProductListScreen({
    super.key,
    this.category = 'All',
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productController = context.read<ProductController>();
      if (widget.category != 'All') {
        productController.filterByCategory(widget.category);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productController = Provider.of<ProductController>(context);
    final cartController = Provider.of<CartController>(context);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _isSearching = false;
                        _searchController.clear();
                        productController.filterByCategory(
                          widget.category == 'All' ? 'All' : widget.category,
                        );
                      });
                    },
                  ),
                ),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    productController.searchProducts(value);
                  } else {
                    productController.filterByCategory(
                      widget.category == 'All' ? 'All' : widget.category,
                    );
                  }
                },
              )
            : Text(
                widget.category == 'All' ? 'All Products' : widget.category,
              ),
        actions: [
          if (!_isSearching)
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _isSearching = true;
                });
              },
            ),
          IconButton(
            icon: Badge(
              label: Text(cartController.getCartCount().toString()),
              backgroundColor: Colors.red,
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CartScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: productController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : productController.error.isNotEmpty
              ? Center(
                  child: Text(
                    productController.error,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : productController.products.isEmpty
                  ? const Center(
                      child: Text('No products found'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.6, // Adjusted ratio
                      ),
                      itemCount: productController.products.length,
                      itemBuilder: (context, index) {
                        final product = productController.products[index];
                        return ProductCard(
                          product: product,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ProductDetailScreen(product: product),
                              ),
                            );
                          },
                        );
                      },
                    ),
    );
  }
}
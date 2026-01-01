import 'package:avodha_ecom_app/config/theme.dart';
import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  final String category;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 110, // Slightly reduced width
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Icon Container
                Container(
                  width: 50, // Reduced from 56
                  height: 50, // Reduced from 56
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getCategoryIcon(category),
                    color: AppTheme.primaryColor,
                    size: 24, // Reduced from 28
                  ),
                ),
                const SizedBox(height: 6), // Reduced from 8
                // Category Name with proper constraints
                SizedBox(
                  height: 32, // Fixed height
                  child: Center(
                    child: Text(
                      _getShortCategoryName(category),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11, // Reduced from 12
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Get shortened category name for display
  String _getShortCategoryName(String category) {
    switch (category.toLowerCase()) {
      case "men's clothing":
        return "Men's";
      case "women's clothing":
        return "Women's";
      case 'electronics':
        return 'Electronics';
      case 'jewelery':
        return 'Jewelry';
      case 'all':
        return 'All';
      default:
        if (category.length > 10) {
          return '${category.substring(0, 9)}...';
        }
        return category;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
        return Icons.electrical_services;
      case 'jewelery':
        return Icons.diamond;
      case "men's clothing":
        return Icons.male;
      case "women's clothing":
        return Icons.female;
      case 'all':
        return Icons.category;
      default:
        return Icons.shopping_bag;
    }
  }
}
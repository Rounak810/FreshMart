
import 'package:crudapp/models/categories.dart';
import 'package:flutter/material.dart';
import 'category_item.dart';

class CategorySection extends StatelessWidget {
  final Future<List<Categories>> categoriesFuture;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategorySection({
    super.key,
    required this.categoriesFuture,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  IconData _getCategoryIcon(String name) {
    switch (name) {
      case 'Fruits':
        return Icons.apple;
      case 'Leafy Greens':
        return Icons.spa;
      case 'Vegetables':
        return Icons.eco;
      default:
        return Icons.grid_view_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Shop by Category',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 15),

        SizedBox(
          height: 110,
          child: FutureBuilder<List<Categories>>(
            future: categoriesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text('Unable to load categories'),
                );
              }

              final categories = snapshot.data ?? [];

              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  CategoryItem(
                    name: 'All',
                    icon: Icons.grid_view_rounded,
                    isSelected: selectedCategory == 'All',
                    onTap: () => onCategorySelected('All'),
                  ),

                  ...categories
                      .where((category) => category.name != 'All')
                      .map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 13),
                      child: CategoryItem(
                        name: category.name,
                        icon: _getCategoryIcon(category.name),
                        isSelected:
                            selectedCategory == category.name,
                        onTap: () =>
                            onCategorySelected(category.name),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

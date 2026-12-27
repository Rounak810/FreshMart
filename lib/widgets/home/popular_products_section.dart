
import 'package:crudapp/models/products.dart';
import 'package:flutter/material.dart';
import 'product_card.dart';

class PopularProductsSection extends StatelessWidget {
  final Future<List<Product>> productsFuture;
  final String selectedCategory;
  final String searchQuery;
  final ValueChanged<Product> onAddToCart;

  const PopularProductsSection({
    super.key,
    required this.productsFuture,
    required this.selectedCategory,
    required this.searchQuery,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Popular Products',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'See all',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        FutureBuilder<List<Product>>(
          future: productsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Error: ${snapshot.error}'),
              );
            }

            final products = snapshot.data ?? [];

            final filteredProducts = products.where((product) {
              final matchesCategory =
                  selectedCategory == 'All' ||
                  product.category == selectedCategory;

              final matchesSearch = product.name
                  .toLowerCase()
                  .contains(searchQuery.toLowerCase());

              return matchesCategory && matchesSearch;
            }).toList();

            if (filteredProducts.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text('No products found!'),
                ),
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: filteredProducts.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 15,
                mainAxisExtent: 245,
              ),
              itemBuilder: (context, index) {
                final product = filteredProducts[index];

                return ProductCard(
                  product: product,
                  onAddToCart: () => onAddToCart(product),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

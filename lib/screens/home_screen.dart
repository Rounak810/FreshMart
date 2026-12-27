
import 'package:crudapp/models/categories.dart';
import 'package:crudapp/models/products.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../services/json_service.dart';
import '../providers/cart_provider.dart';

import '../widgets/home/home_search_bar.dart';
import '../widgets/home/home_banner.dart';
import '../widgets/home/category_section.dart';
import '../widgets/home/popular_products_section.dart';
import '../widgets/common/custom_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> productsFuture;
  late Future<List<Categories>> categoriesFuture;

  String selectedCategory = 'All';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();

    productsFuture = JsonService.loadProducts();
    categoriesFuture = JsonService.loadCategories();
  }

  void _onAddToCart(Product product) {
    context.read<CartProvider>().addToCart(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart!'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'FreshMart 🥬',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              HomeSearchBar(
                onSearch: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),

              const HomeBanner(),

              CategorySection(
                categoriesFuture: categoriesFuture,
                selectedCategory: selectedCategory,
                onCategorySelected: (category) {
                  setState(() {
                    selectedCategory = category;
                  });
                },
              ),

              PopularProductsSection(
                productsFuture: productsFuture,
                selectedCategory: selectedCategory,
                searchQuery: searchQuery,
                onAddToCart: _onAddToCart,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      bottomNavigationBar: CustomBottomNav(
        currentIndex: 0,
        onTap: (index) {
          if (index == 2) {
            context.push('/cart');
          }
        },
      ),
    );
  }
}

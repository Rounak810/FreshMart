
class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final String unit;
  final String image;
  final String description;
  final bool isPopular;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.unit,
    required this.image,
    required this.description,
    required this.isPopular,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      price: (json['price'] as num).toDouble(),
      unit: json['unit'],
      image: json['image'],
      description: json['description'],
      isPopular: json['isPopular'],
    );
  }
}

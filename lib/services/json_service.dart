
import 'dart:convert';
import 'package:crudapp/models/categories.dart';
import 'package:crudapp/models/payment_method.dart';
import 'package:crudapp/models/products.dart';
import 'package:flutter/services.dart';

class JsonService {

  // Load Products
  static Future<List<Product>> loadProducts() async {
    final String response =
        await rootBundle.loadString('assets/json/products.json');

    final List<dynamic> data = jsonDecode(response);

    return data.map((json) => Product.fromJson(json)).toList();
  }

  // Load Categories
  static Future<List<Categories>> loadCategories() async {
    final String response =
        await rootBundle.loadString('assets/json/categories.json');

    final List<dynamic> data = jsonDecode(response);

    return data.map((json) => Categories.fromJson(json)).toList();
  }

  //Payment Methods
  static Future<List<PaymentMethod>> loadPaymentMethods() async {
  final String response = await rootBundle.loadString(
    'assets/json/payment_methods.json',
  );

  final List<dynamic> data = jsonDecode(response);

  return data
      .map((json) => PaymentMethod.fromJson(json))
      .toList();
}
}

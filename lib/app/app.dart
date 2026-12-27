import 'package:crudapp/app/router/app_router.dart';
import 'package:crudapp/providers/cart_provider.dart';
import 'package:crudapp/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CartProvider(),

      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'FreshMart',
        theme: AppTheme.lightTheme,
        routerConfig: appRouter,
      ),
    );
  }
}

import 'package:crudapp/screens/cart_screen.dart';
import 'package:crudapp/screens/checkout_screen.dart';
import 'package:crudapp/screens/home_screen.dart';
import 'package:crudapp/screens/order_success_screen.dart';
import 'package:go_router/go_router.dart';


final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),

    GoRoute(
      path: '/cart',
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: '/checkout',
      builder: (context, state) => const CheckoutScreen(),
    ),

    GoRoute(
      path: '/order-success',
      builder: (context, state) => OrderSuccessScreen(
        orderDetails: state.extra as Map<String, dynamic>,
      ),
    ),
  ],
);
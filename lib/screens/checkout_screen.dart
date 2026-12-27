
import 'package:crudapp/models/payment_method.dart';
import 'package:crudapp/services/json_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/cart_provider.dart';
import '../utils/app_colors.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  late Future<List<PaymentMethod>> paymentMethodsFuture;

  int? selectedPaymentMethodId;

  @override
  void initState() {
    super.initState();
    paymentMethodsFuture = JsonService.loadPaymentMethods();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  void placeOrder(
    CartProvider cart,
    PaymentMethod selectedMethod,
  ) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (cart.items.isEmpty) return;

    final orderTotal = cart.totalPrice + 20;

    final orderDetails = {
      'name': nameController.text.trim(),
      'phone': phoneController.text.trim(),
      'address': addressController.text.trim(),
      'payment': selectedMethod.name,
      'total': orderTotal,
    };

    cart.clearCart();

    context.pushReplacement(
      '/order-success',
      extra: orderDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {

        const deliveryCharge = 20.0;

        final subtotal = cart.totalPrice;
        final grandTotal = subtotal + deliveryCharge;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Checkout',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          body: FutureBuilder<List<PaymentMethod>>(
            future: paymentMethodsFuture,

            builder: (context, snapshot) {

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text('Unable to load payment methods'),
                );
              }

              final methods = (snapshot.data ?? [])
                  .where((method) => method.isActive)
                  .toList();

              if (methods.isEmpty) {
                return const Center(
                  child: Text('No payment methods available'),
                );
              }

              // First payment method selected by default
              final effectiveSelectedId =
                  selectedPaymentMethodId ?? methods.first.id;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      // DELIVERY ADDRESS
                      _sectionTitle(
                        Icons.location_on_outlined,
                        'Delivery Address',
                      ),

                      const SizedBox(height: 16),

                      _textField(
                        controller: nameController,
                        label: 'Full Name',
                        hint: 'Enter your name',
                        icon: Icons.person_outline,
                      ),

                      const SizedBox(height: 14),

                      _textField(
                        controller: phoneController,
                        label: 'Mobile Number',
                        hint: 'Enter mobile number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        validator: (value) {
                          if (value == null ||
                              !RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
                            return 'Enter a valid 10-digit mobile number';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      _textField(
                        controller: addressController,
                        label: 'Full Address',
                        hint: 'House no., Street, Area, City',
                        icon: Icons.home_outlined,
                        maxLines: 3,
                      ),

                      const SizedBox(height: 28),

                      // PAYMENT METHODS
                      _sectionTitle(
                        Icons.payment,
                        'Payment Method',
                      ),

                      const SizedBox(height: 14),

                      ...methods.map((method) {

                        final isSelected =
                            effectiveSelectedId == method.id;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedPaymentMethodId = method.id;
                            });
                          },

                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),

                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFF1F8F1)
                                  : Colors.white,

                              borderRadius: BorderRadius.circular(14),

                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade300,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),

                            child: Row(
                              children: [

                                SvgPicture.asset(
                                  method.logo,
                                  height: 40,
                                  width: 40,
                                  fit: BoxFit.contain,

                                  errorBuilder: (_, __, ___) {
                                    return const Icon(
                                      Icons.account_balance_wallet,
                                      size: 35,
                                      color: AppColors.primary,
                                    );
                                  },
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [

                                      Text(
                                        method.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),

                                      const SizedBox(height: 4),

                                      Text(
                                        method.type,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Radio<int>(
                                  value: method.id,
                                  groupValue: effectiveSelectedId,
                                  activeColor: AppColors.primary,

                                  onChanged: (value) {
                                    setState(() {
                                      selectedPaymentMethodId = value;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 16),

                      // ORDER SUMMARY
                      _sectionTitle(
                        Icons.receipt_long,
                        'Order Summary',
                      ),

                      const SizedBox(height: 16),

                      _summaryRow('Subtotal', subtotal),

                      const SizedBox(height: 10),

                      _summaryRow(
                        'Delivery Charges',
                        deliveryCharge,
                      ),

                      const Divider(height: 25),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [

                          const Text(
                            'Grand Total',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            '₹${grandTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // PLACE ORDER BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 52,

                        child: ElevatedButton(

                          onPressed: cart.items.isEmpty
                              ? null
                              : () {

                                  final selectedMethod = methods.firstWhere(
                                    (method) =>
                                        method.id == effectiveSelectedId,
                                  );

                                  placeOrder(cart, selectedMethod);
                                },

                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),

                          child: const Text(
                            'Place Order',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: 9),

        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,

      validator: validator ?? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },

      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.grey),
        ),
      ),
    );
  }

  Widget _summaryRow(String title, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.grey),
        ),

        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

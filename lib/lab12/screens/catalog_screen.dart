import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import 'cart_screen.dart';

class CatalogScreen extends StatelessWidget {
  final String username;

  const CatalogScreen({
    super.key,
    required this.username,
  });

  static const products = [
    Product(id: 1, name: 'iPhone', price: 500000),
    Product(id: 2, name: 'MacBook', price: 650000),
    Product(id: 3, name: 'AirPods', price: 85000),
    Product(id: 4, name: 'iPad', price: 250000),
    Product(id: 5, name: 'Apple Watch', price: 150000),
    Product(id: 6, name: 'Keyboard', price: 45000),
  ];

  static const icons = [
    Icons.smartphone,
    Icons.laptop_mac,
    Icons.headphones,
    Icons.tablet_mac,
    Icons.watch,
    Icons.keyboard,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Catalog'),
        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              return IconButton(
                icon: Badge(
                  label: Text('${state.count}'),
                  isLabelVisible: state.count > 0,
                  child: const Icon(
                    Icons.shopping_cart,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CartScreen(),
                    ),
                  );
                },
              );
            },
          ),

          const SizedBox(width: 12),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Welcome, $username!',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),

              gridDelegate:
              const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 210,
              ),

              itemCount: products.length,

              itemBuilder: (context, index) {
                final product = products[index];

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Icon(
                          icons[index],
                          size: 55,
                          color: Colors.indigo,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          '${product.price.toStringAsFixed(0)} ₸',
                        ),

                        const SizedBox(height: 8),

                        ElevatedButton.icon(
                          onPressed: () {
                            context.read<CartBloc>().add(
                              AddProductEvent(product),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

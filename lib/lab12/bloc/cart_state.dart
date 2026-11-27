import 'package:equatable/equatable.dart';
import '../models/product.dart';

class CartState extends Equatable {
  final List<Product> items;

  CartState({
    List<Product> items = const [],
  }) : items = List.unmodifiable(items);

  int get count => items.length;

  double get totalPrice {
    return items.fold<double>(
      0.0,
          (total, product) => total + product.price,
    );
  }

  @override
  List<Object> get props => [
    items,
    totalPrice,
    count,
  ];
}

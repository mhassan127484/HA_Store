import 'package:flutter/material.dart';

class ProductArgs {
  final String name;
  final double price;
  final double oldPrice;
  final double rating;
  final int reviews;
  final Color bg;
  final IconData icon;
  final String tag;
  final String category;

  const ProductArgs({
    required this.name,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.reviews,
    required this.bg,
    required this.icon,
    required this.tag,
    required this.category,
  });
}

import 'package:flutter/material.dart';

/// Category names, as stored with each entry, and their icons.
const categoryIcons = <String, IconData>{
  'طعام': Icons.restaurant_outlined,
  'تنقل': Icons.directions_car_outlined,
  'فواتير': Icons.receipt_long_outlined,
  'تسوق': Icons.shopping_bag_outlined,
  'ترفيه': Icons.movie_outlined,
  'صحة': Icons.favorite_border,
  'أخرى': Icons.more_horiz,
};

IconData iconForCategory(String category) =>
    categoryIcons[category] ?? Icons.more_horiz;

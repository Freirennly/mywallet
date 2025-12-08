import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF4361EE);
  static const Color secondary = Color(0xFF3F37C9);
  static const Color accent = Color(0xFF4895EF);
  static const Color background = Color(0xFFF8F9FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color income = Color(0xFF00C853);
  static const Color expense = Color(0xFFF44336);
}

class AppConstants {
  // Categories for transactions
  static const List<String> categories = [
    'Makanan & Minuman',
    'Transportasi',
    'Belanja',
    'Hiburan',
    'Tagihan',
    'Kesehatan',
    'Pendidikan',
    'Investasi',
    'Lainnya',
  ];

  // Payment methods
  static const List<String> paymentMethods = [
    'Tunai',
    'Kartu Kredit',
    'Kartu Debit',
    'E-Wallet',
    'Transfer Bank',
  ];

  // Icons for each category
  static final Map<String, IconData> categoryIcons = {
    'Makanan & Minuman': Icons.restaurant,
    'Transportasi': Icons.directions_car,
    'Belanja': Icons.shopping_cart,
    'Hiburan': Icons.movie,
    'Tagihan': Icons.receipt,
    'Kesehatan': Icons.medical_services,
    'Pendidikan': Icons.school,
    'Investasi': Icons.trending_up,
    'Lainnya': Icons.more_horiz,
  };

  // Colors for each category
  static final Map<String, Color> categoryColors = {
    'Makanan & Minuman': Colors.orange,
    'Transportasi': Colors.blue,
    'Belanja': Colors.purple,
    'Hiburan': Colors.pink,
    'Tagihan': Colors.red,
    'Kesehatan': Colors.green,
    'Pendidikan': Colors.teal,
    'Investasi': Colors.amber,
    'Lainnya': Colors.grey,
  };
}
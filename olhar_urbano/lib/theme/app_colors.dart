import 'package:flutter/material.dart';

/// Paleta oficial do Olhar Urbano. Texto sobre laranja/amarelo usa [dark].
class AppColors {
  static const Color primary = Color(0xFF164A5B);
  static const Color secondary = Color(0xFF4CAF72);
  static const Color background = Color(0xFFF7F8FA);
  static const Color dark = Color(0xFF252525);
  static const Color text = dark;
  static const Color orange = Color(0xFFF5A623);
  static const Color orangeText = Color(0xFF7A3900);
  static const Color orangeDark = Color(0xFFD97818);
  static const Color lightBlue = Color(0xFFDCEFF4);
  static const Color yellow = Color(0xFFF4C542);
  static const Color red = Color(0xFFD9534F);
  static const Color redText = Color(0xFF9B2724);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFB7D9E2);
}

/// Único ponto para trocar a família display definida pela identidade visual.
class AppTypography {
  static const String body = 'Poppins';
  static const String display = 'PathwayGothicOne';
}

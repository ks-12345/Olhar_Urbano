import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/theme/app_colors.dart';
import 'package:olhar_urbano/utils/helpers.dart';

double _contrast(Color first, Color second) {
  final values = [first.computeLuminance(), second.computeLuminance()]..sort();
  return (values[1] + 0.05) / (values[0] + 0.05);
}

void main() {
  test('combinações de texto do tema atendem WCAG AA em fundos claros', () {
    const backgrounds = [Colors.white, AppColors.background];
    const foregrounds = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.orangeText,
      AppColors.dark,
      AppColors.text,
    ];

    for (final background in backgrounds) {
      for (final foreground in foregrounds) {
        expect(
          _contrast(foreground, background),
          greaterThanOrEqualTo(4.5),
          reason: 'Contraste insuficiente entre $foreground e $background',
        );
      }
    }

    for (final status in ['registrada', 'em_andamento', 'resolvida', 'planejada']) {
      expect(
        _contrast(corStatus(status), Colors.white),
        greaterThanOrEqualTo(4.5),
        reason: 'Contraste insuficiente no status $status',
      );
    }
  });
}

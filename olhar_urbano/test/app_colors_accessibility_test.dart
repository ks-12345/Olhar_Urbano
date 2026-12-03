import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:olhar_urbano/theme/app_colors.dart';
import 'package:olhar_urbano/utils/helpers.dart';

double _contrast(Color first, Color second) {
  final values = [first.computeLuminance(), second.computeLuminance()]..sort();
  return (values[1] + 0.05) / (values[0] + 0.05);
}

Color _mix(Color foreground, Color background, double opacity) {
  final front = foreground.toARGB32();
  final back = background.toARGB32();
  int channel(int shift) =>
      ((((front >> shift) & 0xff) * opacity) +
              (((back >> shift) & 0xff) * (1 - opacity)))
          .round();
  return Color.fromARGB(255, channel(16), channel(8), channel(0));
}

void main() {
  test('combinações de texto do tema atendem WCAG AA em fundos claros', () {
    const backgrounds = [Colors.white, AppColors.background];
    const foregrounds = [
      AppColors.primary,
      AppColors.orangeText,
      AppColors.redText,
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
      final chipBackground = _mix(corStatus(status), Colors.white, .12);
      expect(
        _contrast(AppColors.dark, chipBackground),
        greaterThanOrEqualTo(4.5),
        reason: 'Contraste insuficiente no status $status',
      );
    }

    expect(_contrast(AppColors.dark, AppColors.orange), greaterThanOrEqualTo(4.5));
    expect(_contrast(AppColors.dark, AppColors.yellow), greaterThanOrEqualTo(4.5));
    expect(_contrast(AppColors.primary, AppColors.lightBlue), greaterThanOrEqualTo(4.5));
    expect(_contrast(AppColors.dark, AppColors.secondary), greaterThanOrEqualTo(4.5));
    expect(_contrast(AppColors.dark, AppColors.red), greaterThanOrEqualTo(3));
    expect(_contrast(AppColors.white, AppColors.primary), greaterThanOrEqualTo(3));
    expect(_contrast(AppColors.white, const Color(0xFF6A4C93)), greaterThanOrEqualTo(3));
  });
}

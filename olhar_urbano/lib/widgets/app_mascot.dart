import 'package:flutter/material.dart';

class AppMascot extends StatelessWidget {
  const AppMascot({super.key, this.waving = false, this.size = 180});
  final bool waving;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: waving ? 'Mascote Olhar Urbano acenando' : 'Mascote Olhar Urbano sentado',
    child: Image.asset(
      waving ? 'assets/images/mascot_wave.png' : 'assets/images/mascot_idle.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(Icons.pets, size: size * .7, color: const Color(0xFFF5A623)),
    ),
  );
}

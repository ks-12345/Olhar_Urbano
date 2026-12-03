import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.width = 180, this.height = 54});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Logo Olhar Urbano',
    child: Image.asset(
      'assets/images/logo.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_city, size: height * .72, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          const Text('Olhar Urbano', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    ),
  );
}

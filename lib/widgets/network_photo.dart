import 'package:flutter/material.dart';

/// Слика од интернет, со икона ако вчитувањето не успее.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          const Center(child: Icon(Icons.broken_image, size: 40)),
    );
  }
}

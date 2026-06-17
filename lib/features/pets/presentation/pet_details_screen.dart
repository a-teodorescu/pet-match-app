import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class PetDetailsScreen extends StatelessWidget {
  const PetDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Detalii animal',
      subtitle: 'Aici vor apărea detaliile complete ale animalului.',
      icon: Icons.info_outline,
    );
  }
}

import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class AddPetScreen extends StatelessWidget {
  const AddPetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Adaugă animal',
      subtitle: 'Aici vom construi formularul pentru adăugarea unui animal.',
      icon: Icons.add_circle_outline,
    );
  }
}

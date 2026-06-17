import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class MyPetsScreen extends StatelessWidget {
  const MyPetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Animalele mele',
      subtitle: 'Aici utilizatorul își va gestiona animalele adăugate.',
      icon: Icons.favorite,
    );
  }
}

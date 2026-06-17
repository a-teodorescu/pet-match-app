import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Conversație',
      subtitle: 'Ecranul de conversație va fi implementat după matching.',
      icon: Icons.message_outlined,
    );
  }
}

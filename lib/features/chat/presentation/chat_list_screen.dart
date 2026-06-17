import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Chat',
      subtitle: 'Aici vor apărea conversațiile după match.',
      icon: Icons.chat_bubble_outline,
    );
  }
}

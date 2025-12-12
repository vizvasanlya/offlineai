import 'package:flutter/material.dart';

class ChatMessageBubble extends StatelessWidget {
  final String role;
  final String message;

  ChatMessageBubble({required this.role, required this.message});

  @override
  Widget build(BuildContext context) {
    bool isUser = role == "user";

    return Container(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue : Colors.grey[800],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(message, style: TextStyle(fontSize: 16)),
      ),
    );
  }
}

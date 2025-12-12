import 'package:flutter/material.dart';
import '../widgets/chat_message_bubble.dart';
import '../services/ai_service.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Map<String, String>> messages = [];
  TextEditingController controller = TextEditingController();

  Future<void> sendMessage() async {    // <-- FIXED
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({"role": "user", "text": text});
    });

    controller.clear();

    final aiResponse = await AIService.generate(text);   // <-- NOW VALID

    setState(() {
      messages.add({"role": "assistant", "text": aiResponse});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: messages.length,
            itemBuilder: (context, i) {
              return ChatMessageBubble(
                role: messages[i]["role"]!,
                message: messages[i]["text"]!,
              );
            },
          ),
        ),
        Container(
          padding: EdgeInsets.all(10),
          color: Colors.black54,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: "Type a message...",
                    border: OutlineInputBorder(),
                    fillColor: Colors.white12,
                    filled: true,
                  ),
                ),
              ),
              SizedBox(width: 10),
              IconButton(
                icon: Icon(Icons.send, color: Colors.blue),
                onPressed: sendMessage,
              ),
            ],
          ),
        )
      ],
    );
  }
}

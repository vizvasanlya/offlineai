import 'package:flutter/material.dart';
import 'screens/chat_screen.dart';
import 'widgets/sidebar_menu.dart';
import 'screens/models_screen.dart';
import 'screens/settings_screen.dart';
import 'services/ai_service.dart'; 

void main() {
  runApp(LocalAIApp());
}

class LocalAIApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Local AI App",
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: MainHome(),
    );
  }
}

class MainHome extends StatefulWidget {
  @override
  _MainHomeState createState() => _MainHomeState();
}

class _MainHomeState extends State<MainHome> {
  int _selectedSection = 0;

  void changeSection(int index) {
    setState(() {
      _selectedSection = index;
      Navigator.pop(context);
    });
  }

  Widget _getScreen() {
    switch (_selectedSection) {
      case 1:
        return ModelsScreen();
      case 2:
        return SettingsScreen();
      default:
        return ChatScreen();
    }
  }

  @override
  void initState() {
    super.initState();
    AIService.loadModel("/sdcard/localai/models/Phi-3-mini-4k-instruct-q4.gguf");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: SidebarMenu(onSelect: changeSection),
      appBar: AppBar(title: Text("Local AI Assistant")),
      body: _getScreen(),
    );
  }
}

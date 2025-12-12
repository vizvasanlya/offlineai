import 'package:flutter/material.dart';

class SidebarMenu extends StatelessWidget {
  final Function(int) onSelect;

  SidebarMenu({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.blueGrey),
            child: Text("Menu", style: TextStyle(fontSize: 22)),
          ),
          ListTile(
            leading: Icon(Icons.chat),
            title: Text("New Chat"),
            onTap: () => onSelect(0),
          ),
          ListTile(
            leading: Icon(Icons.storage),
            title: Text("Models"),
            onTap: () => onSelect(1),
          ),
          ListTile(
            leading: Icon(Icons.settings),
            title: Text("Settings"),
            onTap: () => onSelect(2),
          ),
          Divider(),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text("Chat History",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          // Later we will show chat history items dynamically
        ],
      ),
    );
  }
}

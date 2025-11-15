// lib/main.dart
import 'package:flutter/material.dart';
import 'prefs_demo.dart';
import 'file_demo.dart';
import 'task_sqflite_page.dart';
import 'task_floor_page.dart';
import 'task_api_page.dart';


void main() {
  runApp(const DataPlaygroundApp());
}

class DataPlaygroundApp extends StatefulWidget {
  const DataPlaygroundApp({super.key});

  @override
  State<DataPlaygroundApp> createState() => _DataPlaygroundAppState();
}

class _DataPlaygroundAppState extends State<DataPlaygroundApp> {
  bool _darkMode = false; // 🔹 Status mode gelap global

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // 🔥 Hilangkan tulisan DEBUG
      title: 'Data Playground',
      theme: ThemeData(
        brightness: _darkMode ? Brightness.dark : Brightness.light,
        colorSchemeSeed: Colors.blueAccent,
        useMaterial3: true,
      ),
      home: DataPlaygroundHome(
        darkMode: _darkMode,
        onThemeChanged: (value) => setState(() => _darkMode = value),
      ),
    );
  }
}

class DataPlaygroundHome extends StatelessWidget {
  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;

  const DataPlaygroundHome({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧩 Data Playground'),
        actions: [
          Row(
            children: [
              const Icon(Icons.light_mode, size: 20),
              Switch(
                value: darkMode,
                onChanged: onThemeChanged,
              ),
              const Icon(Icons.dark_mode, size: 20),
              const SizedBox(width: 12),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildNavButton(context, ' Bab 1: Shared Preferences', const PrefsDemoPage()),
          _buildNavButton(context, ' Bab 2: File Demo', const FileDemoPage()),
          _buildNavButton(context, ' Bab 3: SQLite', const TaskSqflitePage()),
          _buildNavButton(context, ' Bab 4: Floor ORM', const TaskFloorPage()),
          _buildNavButton(context, ' Bab 5–6: REST API (Retrofit + Dio)', const TaskApiPage()),
       ],
      ),
    );
  }

  Widget _buildNavButton(BuildContext context, String title, Widget page) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.all(16),
          textStyle: const TextStyle(fontSize: 16),
        ),
        child: Text(title),
      ),
    );
  }
}

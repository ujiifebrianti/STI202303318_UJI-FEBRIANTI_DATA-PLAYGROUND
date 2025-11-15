// lib/task_api_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TaskApiPage extends StatefulWidget {
  const TaskApiPage({super.key});

  @override
  State<TaskApiPage> createState() => _TaskApiPageState();
}

class _TaskApiPageState extends State<TaskApiPage> {
  final TextEditingController _titleCtrl = TextEditingController();
  List<Map<String, dynamic>> _tasks = [];
  final String _baseUrl = "https://jsonplaceholder.typicode.com/todos"; // contoh API dummy

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // 🔹 GET: ambil data dari API
  Future<void> _loadTasks() async {
    try {
      final res = await http.get(Uri.parse("$_baseUrl?_limit=10"));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          _tasks = data.map((e) => {
                'id': e['id'],
                'title': e['title'],
                'isCompleted': e['completed'],
              }).toList();
        });
      }
    } catch (e) {
      debugPrint("Gagal load data: $e");
    }
  }

  // 🔹 POST: tambah task baru
  Future<void> _addTask() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    try {
      final res = await http.post(
        Uri.parse(_baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({'title': title, 'completed': false}),
      );
      if (res.statusCode == 201) {
        setState(() {
          _tasks.insert(0, {
            'id': DateTime.now().millisecondsSinceEpoch,
            'title': title,
            'isCompleted': false,
          });
          _titleCtrl.clear();
        });
      }
    } catch (e) {
      debugPrint("Gagal tambah data: $e");
    }
  }

  // 🔹 PUT: update status selesai/tidak
  Future<void> _toggleTask(int index) async {
    final task = _tasks[index];
    final newStatus = !task['isCompleted'];
    final id = task['id'];

    try {
      await http.put(
        Uri.parse("$_baseUrl/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({'completed': newStatus}),
      );
      setState(() {
        _tasks[index]['isCompleted'] = newStatus;
      });
    } catch (e) {
      debugPrint("Gagal ubah status: $e");
    }
  }

  // 🔹 DELETE: hapus task
  Future<void> _deleteTask(int index) async {
    final id = _tasks[index]['id'];
    try {
      await http.delete(Uri.parse("$_baseUrl/$id"));
      setState(() {
        _tasks.removeAt(index);
      });
    } catch (e) {
      debugPrint("Gagal hapus task: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌐 Task API (Online)'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTasks,
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔹 Form tambah task
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Judul Tugas',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                  onPressed: _addTask,
                ),
              ],
            ),
          ),

          // 🔹 Daftar task dari API
          Expanded(
            child: _tasks.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _tasks.length,
                    itemBuilder: (_, i) {
                      final t = _tasks[i];
                      return ListTile(
                        title: Text(
                          t['title'],
                          style: TextStyle(
                            decoration: t['isCompleted']
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        leading: IconButton(
                          icon: Icon(
                            t['isCompleted']
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                          ),
                          onPressed: () => _toggleTask(i),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteTask(i),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

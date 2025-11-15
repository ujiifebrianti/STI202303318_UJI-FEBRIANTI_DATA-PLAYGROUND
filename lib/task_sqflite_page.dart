// lib/task_sqflite_page.dart
import 'package:flutter/material.dart';
import 'db_helper.dart';

class TaskSqflitePage extends StatefulWidget {
  const TaskSqflitePage({super.key});

  @override
  State<TaskSqflitePage> createState() => _TaskSqflitePageState();
}

class _TaskSqflitePageState extends State<TaskSqflitePage> {
  List<Map<String, dynamic>> _tasks = [];
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  int _currentPage = 0;
  final int _limit = 10;
  int _totalTasks = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? search}) async {
    final total = await DbHelper.count(search: search);
    final data = await DbHelper.getAll(
      limit: _limit,
      offset: _currentPage * _limit,
      search: search,
    );
    setState(() {
      _tasks = data;
      _totalTasks = total;
    });
  }

  Future<void> _addTask() async {
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (title.isEmpty) return;

    await DbHelper.insert({
      'title': title,
      'description': desc,
      'isCompleted': 0,
    });

    _titleCtrl.clear();
    _descCtrl.clear();
    _load(search: _searchCtrl.text);
  }

  Future<void> _updateTask(Map<String, dynamic> t) async {
    final id = t['id'] as int;
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (title.isEmpty) return;

    await DbHelper.update(id, {'title': title, 'description': desc});
    _titleCtrl.clear();
    _descCtrl.clear();
    _load(search: _searchCtrl.text);
  }

  Future<void> _toggleComplete(Map<String, dynamic> t) async {
    final id = t['id'] as int;
    final newVal = (t['isCompleted'] as int) == 1 ? 0 : 1;
    await DbHelper.update(id, {'isCompleted': newVal});
    _load(search: _searchCtrl.text);
  }

  Future<void> _delete(int id) async {
    await DbHelper.delete(id);
    _load(search: _searchCtrl.text);
  }

  void _nextPage() {
    if ((_currentPage + 1) * _limit < _totalTasks) {
      setState(() => _currentPage++);
      _load(search: _searchCtrl.text);
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      setState(() => _currentPage--);
      _load(search: _searchCtrl.text);
    }
  }

  void _showEditDialog(Map<String, dynamic> task) {
    _titleCtrl.text = task['title'];
    _descCtrl.text = task['description'] ?? '';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('✏️ Edit Tugas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Judul'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              _updateTask(task);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
            ),
            child: const Text('Simpan Perubahan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (_totalTasks / _limit).ceil();

    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Task Manager (SQLite)'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // 🔍 Pencarian
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                labelText: 'Cari tugas...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    _load();
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (val) => _load(search: val),
            ),
          ),

          // ➕ Form tambah tugas
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Judul'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _addTask,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 40),
                  ),
                  child: const Text('Tambah Tugas'),
                ),
              ],
            ),
          ),
          const Divider(),

          // 📋 Daftar tugas
          Expanded(
            child: _tasks.isEmpty
                ? const Center(child: Text('Belum ada tugas.'))
                : ListView.builder(
                    itemCount: _tasks.length,
                    itemBuilder: (_, i) {
                      final t = _tasks[i];
                      final done = (t['isCompleted'] as int) == 1;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        elevation: 3,
                        child: ListTile(
                          title: Text(
                            t['title'],
                            style: TextStyle(
                              decoration: done
                                  ? TextDecoration.lineThrough
                                  : null,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(t['description'] ?? ''),
                          leading: Checkbox(
                            value: done,
                            onChanged: (_) => _toggleComplete(t),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    color: Colors.blueAccent),
                                tooltip: 'Edit',
                                onPressed: () => _showEditDialog(t),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.redAccent),
                                tooltip: 'Hapus',
                                onPressed: () => _delete(t['id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // 🔄 Navigasi halaman
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _prevPage,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(110, 36),
                  ),
                  child: const Text('⬅ Sebelumnya'),
                ),
                const SizedBox(width: 12),
                Text(
                  'Halaman ${_currentPage + 1} dari $totalPages',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(110, 36),
                  ),
                  child: const Text('Berikutnya ➡'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

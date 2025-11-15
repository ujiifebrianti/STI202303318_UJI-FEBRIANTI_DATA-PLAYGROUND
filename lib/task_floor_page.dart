// lib/task_floor_page.dart
import 'package:flutter/material.dart';
import 'app_database.dart';
import 'task_entity.dart';

class TaskFloorPage extends StatefulWidget {
  const TaskFloorPage({super.key});

  @override
  State<TaskFloorPage> createState() => _TaskFloorPageState();
}

class _TaskFloorPageState extends State<TaskFloorPage> {
  late final Future<AppDatabase> _dbFuture;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dbFuture = $FloorAppDatabase.databaseBuilder('app_floor.db').build();
  }

  Future<void> _add() async {
    final db = await _dbFuture;
    if (_titleCtrl.text.trim().isEmpty) return;
    await db.taskDao.insertTask(
      Task(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
      ),
    );
    _titleCtrl.clear();
    _descCtrl.clear();
  }

  Future<void> _toggle(Task t) async {
    final db = await _dbFuture;
    await db.taskDao.updateTask(
      Task(
        id: t.id,
        title: t.title,
        description: t.description,
        isCompleted: !t.isCompleted,
      ),
    );
  }

  Future<void> _delete(Task t) async {
    final db = await _dbFuture;
    await db.taskDao.deleteTask(t);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Task Manager (Floor ORM)')),
      body: FutureBuilder<AppDatabase>(
        future: _dbFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final db = snapshot.data!;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah Tugas'),
                      onPressed: _add,
                    ),
                  ],
                ),
              ),
              const Divider(),

              // 🔹 StreamBuilder: UI auto-refresh jika data berubah
              Expanded(
                child: StreamBuilder<List<Task>>(
                  stream: db.taskDao.watchAllTasks(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final tasks = snapshot.data!;
                    if (tasks.isEmpty) {
                      return const Center(
                        child: Text('Belum ada tugas.'),
                      );
                    }

                    return ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (_, i) {
                        final t = tasks[i];
                        return ListTile(
                          title: Text(
                            t.title,
                            style: TextStyle(
                              decoration: t.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Text(t.description ?? ''),
                          leading: IconButton(
                            icon: Icon(
                              t.isCompleted
                                  ? Icons.check_box
                                  : Icons.check_box_outline_blank,
                            ),
                            onPressed: () => _toggle(t),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _delete(t),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

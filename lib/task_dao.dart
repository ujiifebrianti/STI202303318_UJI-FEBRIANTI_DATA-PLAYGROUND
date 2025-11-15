// lib/task_dao.dart
import 'package:floor/floor.dart';
import 'task_entity.dart';

@dao
abstract class TaskDao {
  // 🔹 Stream agar UI auto-update saat data berubah
  @Query('SELECT * FROM Task ORDER BY id DESC')
  Stream<List<Task>> watchAllTasks();

  @insert
  Future<int> insertTask(Task task);

  @update
  Future<int> updateTask(Task task);

  @delete
  Future<int> deleteTask(Task task);
}

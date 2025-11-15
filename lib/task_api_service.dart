// lib/task_api_service.dart
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'task_api_model.dart';

part 'task_api_service.g.dart';

// 🔹 Ganti dengan base URL dari mockapi.io milikmu
@RestApi(baseUrl: 'https://66b8f0d035326f438cd69ab8.mockapi.io/api/v1/')
abstract class TaskApiService {
  factory TaskApiService(Dio dio, {String baseUrl}) = _TaskApiService;

  @GET('/tasks')
  Future<List<TaskDto>> getTasks();

  @GET('/tasks/{id}')
  Future<TaskDto> getTaskById(@Path('id') int id);

  @POST('/tasks')
  Future<TaskDto> createTask(@Body() TaskDto task);

  @PUT('/tasks/{id}')
  Future<TaskDto> updateTask(@Path('id') int id, @Body() TaskDto task);

  @DELETE('/tasks/{id}')
  Future<void> deleteTask(@Path('id') int id);
}

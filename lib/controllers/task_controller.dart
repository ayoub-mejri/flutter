import 'package:flutter_to_do_app/db/db_helper.dart';
import 'package:flutter_to_do_app/models/task.dart';
import 'package:get/get.dart';

class TaskController extends GetxController {
  var taskList = <Task>[].obs;

  @override
  void onReady() {
    super.onReady();
    getTasks();
  }

  Future<int> addTask({required Task task}) async {
    return await DbHelper.insert(task.toJson());
  }

  void getTasks() async {
    List<Map<String, dynamic>> tasks = await DbHelper.query();
    taskList.assignAll(tasks.map((data) => Task.fromJson(data)).toList());
  }

  void delete(Task task) {
    DbHelper.delete(task);  // ← Passe l'objet Task, pas juste l'ID
    getTasks();
  }

  void markTaskCompleted(int id) async {
    await DbHelper.update(id);
    getTasks();
  }

  void deleteAllTasks() async {
    await DbHelper.deleteAll();
    getTasks();
  }
  Future<int> updateTask(Task task) async {
    int result = await DbHelper.updateTask(task);
    getTasks();
    return result;
  }
}

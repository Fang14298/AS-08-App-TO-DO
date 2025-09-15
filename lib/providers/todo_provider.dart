import 'package:flutter/foundation.dart';
import '../models/todo.dart';
import '../services/todo_db.dart';

class TodoProvider extends ChangeNotifier {
  final _db = TodoDB();
  List<Todo> _items = [];
  bool _isLoading = false;
  List<Todo> get items => _items;
  bool get isLoading => _isLoading;
  // โหลดจำก DB ครั้งแรก
  Future<void> loadTodos() async {
    _isLoading = true;
    notifyListeners();
    _items = await _db.getTodos();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTodo(String title, {String description = '', DateTime? dueDate, String priority = 'กลาง'}) async {
    if (title.trim().isEmpty) return;
    final todo = Todo(title: title, description: description, dueDate: dueDate, priority: priority);
    await _db.insertTodo(todo);
    await loadTodos(); // โหลดใหม่เพื่อให้ id ล่ำสุดเข้ำ list
  }

  Future<void> toggleDone(Todo todo) async {
    final updated = Todo(
      id: todo.id,
      title: todo.title,
      description: todo.description,
      dueDate: todo.dueDate,
      priority: todo.priority,
      isDone: !todo.isDone,
    );
    await _db.updateTodo(updated);
    final idx = _items.indexWhere((t) => t.id == todo.id);
    if (idx != -1) {
      _items[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> editTodo(Todo todo, {String? title, String? description, DateTime? dueDate, String? priority}) async {
    final updated = Todo(
      id: todo.id,
      title: title ?? todo.title,
      description: description ?? todo.description,
      dueDate: dueDate ?? todo.dueDate,
      priority: priority ?? todo.priority,
      isDone: todo.isDone,
    );
    await _db.updateTodo(updated);
    final idx = _items.indexWhere((t) => t.id == todo.id);
    if (idx != -1) {
      _items[idx] = updated;
      notifyListeners();
    }
  }

  Future<void> deleteTodo(Todo todo) async {
    if (todo.id == null) return;
    await _db.deleteTodo(todo.id!);
    _items.removeWhere((t) => t.id == todo.id);
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _db.clearAll();
    _items = [];
    notifyListeners();
  }
}

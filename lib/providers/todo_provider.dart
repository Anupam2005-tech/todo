import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/todo.dart';

class TodoProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<Todo> _todos = [];
  bool _isLoading = false;

  // Cache last deleted todo for undo functionality
  Todo? _lastDeleted;
  int? _lastDeletedIndex;

  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;

  // Fetch all todos from database
  Future<void> fetchTodos() async {
    _isLoading = true;
    notifyListeners();

    _todos = await _dbHelper.getTodos();

    _isLoading = false;
    notifyListeners();
  }

  // Add a new todo
  Future<void> addTodo(Todo todo) async {
    final id = await _dbHelper.insertTodo(todo);
    _todos.insert(0, todo.copyWith(id: id));
    notifyListeners();
  }

  // Update an existing todo
  Future<void> updateTodo(Todo todo) async {
    await _dbHelper.updateTodo(todo);
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      _todos[index] = todo;
      notifyListeners();
    }
  }

  // Toggle completion status
  Future<void> toggleTodo(Todo todo) async {
    final updated = todo.copyWith(isCompleted: !todo.isCompleted);
    await _dbHelper.updateTodo(updated);
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      _todos[index] = updated;
      notifyListeners();
    }
  }

  // Delete a todo (with undo support)
  Future<void> deleteTodo(int id) async {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      _lastDeleted = _todos[index];
      _lastDeletedIndex = index;
      _todos.removeAt(index);
      notifyListeners();

      await _dbHelper.deleteTodo(id);
    }
  }

  // Undo last deletion
  Future<void> undoDelete() async {
    if (_lastDeleted != null && _lastDeletedIndex != null) {
      // Re-insert into database with a fresh id
      final id = await _dbHelper.insertTodo(_lastDeleted!);
      final restored = _lastDeleted!.copyWith(id: id);

      // Clamp index to valid range
      final insertIndex = _lastDeletedIndex!.clamp(0, _todos.length);
      _todos.insert(insertIndex, restored);

      _lastDeleted = null;
      _lastDeletedIndex = null;
      notifyListeners();
    }
  }

  bool get canUndo => _lastDeleted != null;
}

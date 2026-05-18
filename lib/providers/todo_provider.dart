import 'package:flutter/foundation.dart';
import '../models/todo.dart';
import '../services/todo_service.dart';

enum LoadingState { idle, loading, error }

class TodoProvider with ChangeNotifier {
  final TodoService _service = TodoService();

  List<Todo> _todos = [];
  LoadingState _state = LoadingState.idle;
  String _errorMessage = '';

  // Getters
  List<Todo> get todos => _todos;
  LoadingState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == LoadingState.loading;

  void _setState(LoadingState s, [String error = '']) {
    _state = s;
    _errorMessage = error;
    notifyListeners();
  }

  // READ
  Future<void> fetchTodos() async {
    _setState(LoadingState.loading);
    try {
      _todos = await _service.fetchTodos();
      _setState(LoadingState.idle);
    } catch (e) {
      _setState(LoadingState.error, e.toString());
    }
  }

  // CREATE
  Future<void> addTodo(String title) async {
    try {
      final newTodo = await _service.createTodo(title);
      _todos.insert(0, newTodo);
      notifyListeners();
    } catch (e) {
      _setState(LoadingState.error, e.toString());
    }
  }

  // UPDATE — optimistic update, skip API if id > 200 (locally added todos)
  Future<void> toggleTodo(Todo todo) async {
    final updated = todo.copyWith(completed: !todo.completed);
    final index = _todos.indexWhere((t) => t.id == todo.id);

    // Update UI instantly
    _todos[index] = updated;
    notifyListeners();

    // Only call API for todos that actually exist on the server
    // JSONPlaceholder only has todos with id 1-200
    if (todo.id <= 200) {
      try {
        await _service.updateTodo(updated);
      } catch (e) {
        // Revert if API fails
        _todos[index] = todo;
        notifyListeners();
      }
    }
    // For newly added todos (id > 200), just keep the local update
  }

  // DELETE
  Future<void> deleteTodo(int id) async {
    try {
      await _service.deleteTodo(id);
      _todos.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      _setState(LoadingState.error, e.toString());
    }
  }
}
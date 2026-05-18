import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/todo.dart';

class TodoService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/todos';

  // READ — get list of todos from API
  Future<List<Todo>> fetchTodos() async {
    final response = await http.get(Uri.parse('$_baseUrl?_limit=10'));

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);

      // English titles to replace the Latin ones
      final List<String> englishTitles = [
        'Buy groceries',
        'Finish homework',
        'Call the doctor',
        'Clean the house',
        'Read a book',
        'Go for a walk',
        'Pay the bills',
        'Fix the bug',
        'Reply to emails',
        'Prepare for meeting',
      ];

      final List<Todo> todos = [];
      for (int i = 0; i < data.length; i++) {
        final json = data[i];
        todos.add(Todo(
          id: json['id'],
          title: englishTitles[i],
          completed: json['completed'],
        ));
      }
      return todos;
    } else {
      throw Exception('Failed to load todos');
    }
  }

  // CREATE — add a new todo
  Future<Todo> createTodo(String title) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'title': title,
        'completed': false,
        'userId': 1,
      }),
    );

    if (response.statusCode == 201) {
      return Todo.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create todo');
    }
  }

  // UPDATE — edit an existing todo
  Future<Todo> updateTodo(Todo todo) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${todo.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(todo.toJson()),
    );

    if (response.statusCode == 200) {
      return Todo.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update todo');
    }
  }

  // DELETE — remove a todo
  Future<void> deleteTodo(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete todo');
    }
  }
}
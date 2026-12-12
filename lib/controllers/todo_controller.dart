import 'package:flutter/foundation.dart';

import '../models/todo.dart';
import '../services/todo_storage.dart';

enum TodoFilter { all, active, done }

/// Menyimpan state aplikasi. Halaman memanggil method di sini, lalu
/// [notifyListeners] memberi tahu UI untuk membangun ulang tampilannya.
class TodoController extends ChangeNotifier {
  TodoController(this._storage);

  final TodoStorage _storage;
  final List<Todo> _todos = [];
  TodoFilter _filter = TodoFilter.all;
  bool _loading = true;
  int _nextId = 0;

  bool get loading => _loading;
  TodoFilter get filter => _filter;
  List<Todo> get all => List.unmodifiable(_todos);
  int get activeCount => _todos.where((todo) => !todo.done).length;
  int get doneCount => _todos.where((todo) => todo.done).length;

  List<Todo> get visible {
    return switch (_filter) {
      TodoFilter.all => all,
      TodoFilter.active => _todos.where((todo) => !todo.done).toList(),
      TodoFilter.done => _todos.where((todo) => todo.done).toList(),
    };
  }

  Todo? byId(String id) {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  Future<void> load() async {
    _todos
      ..clear()
      ..addAll(await _storage.load());
    _loading = false;
    notifyListeners();
  }

  void setFilter(TodoFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<Todo> add({required String title, String note = '', DateTime? dueDate}) async {
    final now = DateTime.now();
    final todo = Todo(
      id: '${now.microsecondsSinceEpoch}-${_nextId++}',
      title: title.trim(),
      note: note.trim(),
      dueDate: dueDate,
      createdAt: now,
    );
    _todos.insert(0, todo);
    await _commit();
    return todo;
  }

  Future<void> update(Todo updated) async {
    final index = _todos.indexWhere((todo) => todo.id == updated.id);
    if (index == -1) return;
    _todos[index] = updated;
    await _commit();
  }

  Future<void> toggle(String id) async {
    final todo = byId(id);
    if (todo == null) return;
    await update(todo.copyWith(done: !todo.done));
  }

  /// Menghapus to-do dan mengembalikan posisinya, untuk fitur "Batalkan".
  Future<int> remove(String id) async {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index == -1) return -1;
    _todos.removeAt(index);
    await _commit();
    return index;
  }

  Future<void> restore(Todo todo, int index) async {
    _todos.insert(index.clamp(0, _todos.length), todo);
    await _commit();
  }

  Future<void> clearDone() async {
    _todos.removeWhere((todo) => todo.done);
    await _commit();
  }

  Future<void> _commit() async {
    notifyListeners();
    await _storage.save(_todos);
  }
}
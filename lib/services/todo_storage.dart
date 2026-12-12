import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

/// Menyimpan daftar to-do di penyimpanan lokal perangkat sebagai JSON.
class TodoStorage {
  static const _key = 'todos';

  Future<List<Todo>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((item) => Todo.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> save(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(todos.map((todo) => todo.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
import 'package:flutter/material.dart';

import 'controllers/todo_controller.dart';
import 'pages/home_page.dart';
import 'services/todo_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = TodoController(TodoStorage())..load();
  runApp(TodoApp(controller: controller));
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key, required this.controller});

  final TodoController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: HomePage(controller: controller),
    );
  }
}
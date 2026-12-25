import 'package:flutter/material.dart';
import 'package:grafos/tema.dart';
import 'package:grafos/views/main_menu.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Graph-Maker',
      debugShowCheckedModeBanner: false,
      theme: tema,
      home: const MainMenu(),
    );
  }
}

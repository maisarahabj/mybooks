import 'package:flutter/material.dart';

class MyBooksApp extends StatelessWidget {
  const MyBooksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyBooks',
      debugShowCheckedModeBanner: false,
      home: const Scaffold(
        body: SafeArea(child: Center(child: Text('MyBooks project is ready'))),
      ),
    );
  }
}

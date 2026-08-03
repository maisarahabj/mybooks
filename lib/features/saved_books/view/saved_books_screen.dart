import 'package:flutter/material.dart';

class SavedBooksScreen extends StatelessWidget {
  const SavedBooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Books')),
      body: const Center(child: Text('Saved Books screen placeholder')),
    );
  }
}

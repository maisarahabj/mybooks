import 'package:flutter/material.dart';

class QrScannerScreen extends StatelessWidget {
  const QrScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Book QR Code')),
      body: const Center(child: Text('Scan Book QR Code screen placeholder')),
    );
  }
}

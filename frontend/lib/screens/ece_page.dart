import 'package:flutter/material.dart';

class EcePage extends StatelessWidget {
  const EcePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Electronics Engineering")),
      body: const Center(
        child: Text("ECE Course Page"),
      ),
    );
  }
}
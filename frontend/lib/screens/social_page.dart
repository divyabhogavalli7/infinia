import 'package:flutter/material.dart';

class SocialPage extends StatelessWidget {
  const SocialPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("SocialApp Page")),
      body: const Center(
        child: Text(
          "This is a new page opened from top left",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
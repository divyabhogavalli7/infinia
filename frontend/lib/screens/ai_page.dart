import 'branch_page.dart';
import 'package:flutter/material.dart';

class AiPage extends StatelessWidget {
  const AiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "AI",
      subtitle: "Artificial Intelligence",
      description: "Machine learning, neural networks and AI systems",
      icon: Icons.psychology,
    );
  }
}
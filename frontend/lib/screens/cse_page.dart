import 'branch_page.dart';
import 'package:flutter/material.dart';

class CsePage extends StatelessWidget {
  const CsePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "CSE",
      subtitle: "Computer Science Engineering",
      description: "Master programming, algorithms, AI, and software development",
      icon: Icons.laptop,
    );
  }
}
import 'branch_page.dart';
import 'package:flutter/material.dart';

class DataSciencePage extends StatelessWidget {
  const DataSciencePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "Data Science",
      subtitle: "Data Science Engineering",
      description: "Data analysis, machine learning and AI models",
      icon: Icons.analytics,
    );
  }
}
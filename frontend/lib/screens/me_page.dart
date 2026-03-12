import 'branch_page.dart';
import 'package:flutter/material.dart';

class MePage extends StatelessWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "Mechanical",
      subtitle: "Mechanical Engineering",
      description: "Learn machines, thermodynamics, robotics and manufacturing",
      icon: Icons.settings,
    );
  }
}
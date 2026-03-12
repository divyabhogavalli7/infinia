import 'branch_page.dart';
import 'package:flutter/material.dart';

class RoboticsPage extends StatelessWidget {
  const RoboticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "Robotics",
      subtitle: "Robotics Engineering",
      description: "Robots, automation and intelligent machines",
      icon: Icons.smart_toy,
    );
  }
}
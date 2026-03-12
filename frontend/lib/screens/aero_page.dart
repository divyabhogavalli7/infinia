import 'branch_page.dart';
import 'package:flutter/material.dart';

class AeroPage extends StatelessWidget {
  const AeroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "Aerospace",
      subtitle: "Aeronautical Engineering",
      description: "Aircraft design, aerodynamics and space technology",
      icon: Icons.flight,
    );
  }
}
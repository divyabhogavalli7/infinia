import 'branch_page.dart';
import 'package:flutter/material.dart';

class AutoPage extends StatelessWidget {
  const AutoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "Automobile",
      subtitle: "Automobile Engineering",
      description: "Vehicle design, engines and automotive technology",
      icon: Icons.directions_car,
    );
  }
}
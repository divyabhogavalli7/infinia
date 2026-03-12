import 'branch_page.dart';
import 'package:flutter/material.dart';

class ChemicalPage extends StatelessWidget {
  const ChemicalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "Chemical",
      subtitle: "Chemical Engineering",
      description: "Industrial chemistry and process engineering",
      icon: Icons.biotech,
    );
  }
}
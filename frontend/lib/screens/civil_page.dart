import 'branch_page.dart';
import 'package:flutter/material.dart';

class CivilPage extends StatelessWidget {
  const CivilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "Civil",
      subtitle: "Civil Engineering",
      description: "Infrastructure, construction and structural engineering",
      icon: Icons.account_tree,
    );
  }
}
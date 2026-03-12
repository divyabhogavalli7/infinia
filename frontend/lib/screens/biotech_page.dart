import 'branch_page.dart';
import 'package:flutter/material.dart';

class BiotechPage extends StatelessWidget {
  const BiotechPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BranchPage(
      title: "Biotech",
      subtitle: "Biotechnology",
      description: "Biology, genetics and biomedical innovations",
      icon: Icons.science,
    );
  }
}
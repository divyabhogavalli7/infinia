import 'package:flutter/material.dart';
import 'engineering_page.dart';
import 'mbbs_page.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search Courses"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(40),

        child: Column(
          children: [

            /// SEARCH BAR
            TextField(
              decoration: InputDecoration(
                hintText: "Search courses...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            const SizedBox(height:30),

            /// ENGINEERING
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity,50),
              ),
              onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EngineeringPage(),
                  ),
                );
              },
              child: const Text("Engineering"),
            ),

            const SizedBox(height:20),

            /// MBBS
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity,50),
              ),
              onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MbbsPage(),
                  ),
                );
              },
              child: const Text("MBBS"),
            ),

          ],
        ),
      ),
    );
  }
}
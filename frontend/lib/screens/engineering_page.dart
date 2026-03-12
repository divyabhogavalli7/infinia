import 'package:flutter/material.dart';

import 'cse_page.dart';
import 'ece_page.dart';
import 'me_page.dart';
import 'civil_page.dart';
import 'ai_page.dart';
import 'biotech_page.dart';
import 'aero_page.dart';
import 'auto_page.dart';

class EngineeringPage extends StatelessWidget {
  const EngineeringPage({super.key});

  Widget bubble(
    BuildContext context,
    IconData icon,
    Color color,
    double left,
    double top,
    Widget page,
  ) {
    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.6),
                blurRadius: 25,
              )
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final size = MediaQuery.of(context).size;

    double cx = size.width / 2;
    double cy = size.height / 2 + 30;

    return Scaffold(
      backgroundColor: const Color(0xFF020A1A),

      body: Stack(
        children: [

          /// TITLE
          const Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  "Explore Engineering\nBranches",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Click on any course to explore videos",
                  style: TextStyle(color: Colors.white60),
                )
              ],
            ),
          ),

          /// OUTER RING
          Positioned(
            left: cx - 150,
            top: cy - 150,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
            ),
          ),

          /// INNER RING
          Positioned(
            left: cx - 100,
            top: cy - 100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white10),
              ),
            ),
          ),

          /// CENTER
          Positioned(
            left: cx - 70,
            top: cy - 70,
            child: Container(
              width: 140,
              height: 140,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.purple],
                ),
              ),
              child: const Center(
                child: Text(
                  "B.Tech\nEngineering",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          /// TOP (AI)
          bubble(context, Icons.public, Colors.deepPurple, cx - 35, cy - 170, const AiPage()),

          /// CSE
          bubble(context, Icons.laptop, Colors.cyan, cx - 35, cy - 110, const CsePage()),

          /// AUTOMOBILE
          bubble(context, Icons.directions_car, Colors.red, cx - 170, cy - 20, const AutoPage()),

          /// ECE
          bubble(context, Icons.satellite_alt, Colors.pink, cx - 120, cy - 10, const EcePage()),

          /// MECHANICAL
          bubble(context, Icons.settings, Colors.orange, cx + 70, cy - 20, const MePage()),

          /// TOOL ENGINEERING
          bubble(context, Icons.handyman, Colors.teal, cx + 120, cy - 30, const MePage()),

          /// CIVIL
          bubble(context, Icons.construction, Colors.green, cx - 120, cy + 70, const CivilPage()),

          /// BIOTECH
          bubble(context, Icons.biotech, Colors.lightGreen, cx - 170, cy + 110, const BiotechPage()),

          /// ELECTRICAL
          bubble(context, Icons.flash_on, Colors.yellow, cx - 30, cy + 110, const EcePage()),

          /// AEROSPACE
          bubble(context, Icons.flight, Colors.blueAccent, cx + 70, cy + 90, const AeroPage()),

        ],
      ),
    );
  }
}
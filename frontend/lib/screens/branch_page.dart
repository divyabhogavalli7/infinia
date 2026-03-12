import 'package:flutter/material.dart';

class BranchPage extends StatelessWidget {

  final String title;
  final String subtitle;
  final String description;
  final IconData icon;

  const BranchPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
  });

  Widget statCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1625),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [

            Icon(icon, color: color),

            const SizedBox(height: 10),

            Text(
              value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),

            Text(
              label,
              style: const TextStyle(color: Colors.white60),
            )

          ],
        ),
      ),
    );
  }

  Widget videoCard() {
    return Container(
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1625),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Stack(
        children: [

          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              "https://images.unsplash.com/photo-1518770660439-4636190af475",
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          const Positioned(
            left: 0,
            right: 0,
            bottom: 120,
            child: Center(
              child: CircleAvatar(
                radius: 35,
                backgroundColor: Colors.white54,
                child: Icon(Icons.play_arrow, size: 40),
              ),
            ),
          ),

        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF020A1A),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// HEADER
            Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [

                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),

                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: Colors.cyan,
                        borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, color: Colors.white),
                  ),

                  const SizedBox(width: 10),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),

                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white60),
                      ),

                    ],
                  ),

                  const Spacer(),

                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.blue, Colors.purple],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: () {},
                    ),
                  )
                ],
              ),
            ),

            /// STATS
            Row(
              children: [
                statCard("125K", "Students", Icons.people, Colors.cyan),
                statCard("5", "Videos", Icons.video_camera_back, Colors.purple),
                statCard("#1", "Trending", Icons.trending_up, Colors.green),
              ],
            ),

            const SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                description,
                style: const TextStyle(color: Colors.white70),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView(
                children: [
                  videoCard(),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
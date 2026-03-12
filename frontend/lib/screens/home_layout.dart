import 'package:flutter/material.dart';
import '../services/auth_service.dart';

import 'home_feed.dart';
import 'explore_screen.dart';
import 'notifications_screen.dart';
import 'messages_screen.dart';
import 'bookmarks_screen.dart';
import 'profile_screen.dart';

class HomeLayout extends StatefulWidget {
  const HomeLayout({super.key});

  @override
  State<HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends State<HomeLayout> {

  int selectedIndex = 0;
  Map? user;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() async {
    final u = await AuthService.getStoredUser();

    setState(() {
      user = u;
    });
  }

  Widget sidebarItem(IconData icon, String title, int index) {

    return InkWell(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },

      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),

        decoration: BoxDecoration(
          color: selectedIndex == index
              ? Colors.grey[200]
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),

        child: Row(
          children: [

            Icon(icon),

            const SizedBox(width: 12),

            Text(
              title,
              style: const TextStyle(fontSize: 16),
            ),

          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    /// create pages AFTER user loads
    final pages = [

      const HomeFeed(),
      const ExploreScreen(),

      /// pass userId to notifications
      NotificationsScreen(userId: user!['_id']),

      const MessagesScreen(),
      const BookmarksScreen(),

      /// pass userId to profile
      ProfileScreen(userId: user!['_id']),
    ];

    return Scaffold(

      body: Row(
        children: [

          /// LEFT SIDEBAR
          Container(
            width: 250,
            color: Colors.white,
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "SocialApp",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 40),

                sidebarItem(Icons.home, "Home", 0),
                sidebarItem(Icons.explore, "Explore", 1),
                sidebarItem(Icons.notifications, "Notifications", 2),
                sidebarItem(Icons.message, "Messages", 3),
                sidebarItem(Icons.bookmark_border, "Bookmarks", 4),
                sidebarItem(Icons.person_outline, "Profile", 5),

                const Spacer(),

                /// USER PROFILE
                InkWell(
                  onTap: () {
                    setState(() {
                      selectedIndex = 5;
                    });
                  },

                  child: Row(
                    children: [

                      CircleAvatar(
                        radius: 18,
                        backgroundImage: user?["profileImage"] != null
                            ? NetworkImage(
                                "http://127.0.0.1:5000${user?["profileImage"]}")
                            : null,
                        child: user?["profileImage"] == null
                            ? const Icon(Icons.person)
                            : null,
                      ),

                      const SizedBox(width: 10),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            user?["name"] ?? "",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            "@${user?["username"] ?? ""}",
                            style: const TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                        ],
                      )
                    ],
                  ),
                )

              ],
            ),
          ),

          /// RIGHT SIDE CONTENT
          Expanded(
            child: pages[selectedIndex],
          )

        ],
      ),
    );
  }
}
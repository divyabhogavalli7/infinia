import 'package:flutter/material.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  bool loading = true;

  List posts = [];

  String name = "";
  String username = "";
  String bio = "";
  String email = "";
  String profileImage = "";

  int followers = 0;
  int following = 0;

  String currentUserId = "";

  /// FOR OPENING OTHER USER PROFILE
  String openedUserId = "";
  bool isOtherUser = false;
  bool checkedArguments = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  /// LOAD CURRENT USER PROFILE
  Future loadProfile() async {

    try {

      final user = await AuthService.getStoredUser();

      if (user == null) return;

      currentUserId = user["_id"];

      final userPosts =
          await PostService.getUserPosts(currentUserId);

      if (!mounted) return;

      setState(() {

        name = user["name"] ?? "";
        username = user["username"] ?? "";
        bio = user["bio"] ?? "";
        email = user["email"] ?? "";
        profileImage = user["profileImage"] ?? "";

        followers = (user["followers"] ?? []).length;
        following = (user["following"] ?? []).length;

        posts = userPosts;

        loading = false;

      });

    } catch (e) {

      print("Profile load error: $e");

      setState(() {
        loading = false;
      });

    }

  }

  /// LOAD OTHER USER PROFILE
  Future loadOtherProfile(String userId) async {

    try {

      final userPosts =
          await PostService.getUserPosts(userId);

      if (userPosts.isEmpty) {

        setState(() {
          loading = false;
        });

        return;

      }

      final user = userPosts[0]["user"];

      setState(() {

        name = user["name"] ?? "";
        username = user["username"] ?? "";
        bio = user["bio"] ?? "";
        email = user["email"] ?? "";
        profileImage = user["profileImage"] ?? "";

        followers = 0;
        following = 0;

        posts = userPosts;

        loading = false;

      });

    } catch (e) {

      print("Other profile load error: $e");

      setState(() {
        loading = false;
      });

    }

  }

  @override
  Widget build(BuildContext context) {

    /// CHECK IF PROFILE OPENED FROM POST
    if (!checkedArguments) {

      final args = ModalRoute.of(context)?.settings.arguments;

      if (args != null) {

        openedUserId = args.toString();
        isOtherUser = true;

        loadOtherProfile(openedUserId);

      }

      checkedArguments = true;
    }

    if (loading) {

      return const Center(
        child: CircularProgressIndicator(),
      );

    }

    return Padding(
      padding: const EdgeInsets.all(30),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          /// PROFILE HEADER
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              CircleAvatar(
                radius: 40,
                backgroundImage: profileImage.isNotEmpty
                    ? NetworkImage(
                        "http://127.0.0.1:5000$profileImage?t=${DateTime.now().millisecondsSinceEpoch}",
                      )
                    : null,
                child: profileImage.isEmpty
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),

              const SizedBox(width: 20),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      name.isEmpty ? username : name,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),

                    Text("@$username"),

                    const SizedBox(height: 5),

                    Text(
                      bio.isEmpty ? "No bio yet" : bio,
                    ),

                    const SizedBox(height: 10),

                    /// EDIT PROFILE BUTTON (ONLY FOR OWN PROFILE)
                    if (!isOtherUser)
                    ElevatedButton(
                      onPressed: () async {

                        final result = await Navigator.pushNamed(
                          context,
                          "/editProfile",
                        );

                        if (result != null && result is Map) {

                          final updatedUser =
                              result as Map<String, dynamic>;

                          setState(() {

                            name = updatedUser["name"] ?? "";
                            username = updatedUser["username"] ?? "";
                            bio = updatedUser["bio"] ?? "";
                            email = updatedUser["email"] ?? "";
                            profileImage =
                                updatedUser["profileImage"] ?? "";

                          });

                        }

                      },
                      child: const Text("Edit Profile"),
                    ),

                  ],
                ),
              ),

              /// MENU
              PopupMenuButton<String>(

                onSelected: (value) async {

                  if (value == "logout") {

                    await AuthService.logout();

                    if (!mounted) return;

                    Navigator.pushReplacementNamed(
                        context,
                        "/login");

                  }

                  if (value == "addAccount") {

                    Navigator.pushReplacementNamed(
                        context,
                        "/login");

                  }

                },

                itemBuilder: (context) => [

                  const PopupMenuItem(
                    value: "addAccount",
                    child: Text("Add Account"),
                  ),

                  const PopupMenuItem(
                    value: "logout",
                    child: Text("Logout"),
                  ),

                ],

              ),

            ],
          ),

          const SizedBox(height: 20),

          /// STATS
          Row(
            children: [

              Text("${posts.length} Posts   "),
              Text("$followers Followers   "),
              Text("$following Following"),

            ],
          ),

          const SizedBox(height: 20),

          /// POSTS GRID
          Expanded(
            child: GridView.builder(

              itemCount: posts.length,

              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
              ),

              itemBuilder: (context, index) {

                final post = posts[index];

                return Image.network(
                  "http://127.0.0.1:5000${post["image"]}",
                  fit: BoxFit.cover,
                );

              },

            ),
          ),

        ],
      ),
    );
  }
}
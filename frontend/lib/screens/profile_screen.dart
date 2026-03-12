import 'package:flutter/material.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';
import '../services/follow_service.dart';
import '../widgets/post_view_modal.dart';
import '../widgets/video_post.dart';

class ProfileScreen extends StatefulWidget {

  final String userId;

  const ProfileScreen({super.key, required this.userId});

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

  bool isFollowing = false;

  String currentUserId = "";

  String openedUserId = "";
  bool isOtherUser = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future loadProfile() async {

    try {

      final user = await AuthService.getStoredUser();

      if (user == null) return;

      currentUserId = user["_id"].toString();

      final userPosts =
          await PostService.getUserPosts(widget.userId);

      if (userPosts.isEmpty) {
        setState(() {
          loading = false;
        });
        return;
      }

      final profileUser = userPosts[0]["user"];

      setState(() {

        name = profileUser["name"] ?? "";
        username = profileUser["username"] ?? "";
        bio = profileUser["bio"] ?? "";
        email = profileUser["email"] ?? "";
        profileImage = profileUser["profileImage"] ?? "";

        followers = (profileUser["followers"] ?? []).length;
        following = (profileUser["following"] ?? []).length;

        posts = userPosts;

        isOtherUser = widget.userId != currentUserId;

        isFollowing =
            (profileUser["followers"] ?? []).contains(currentUserId);

        loading = false;

      });

    } catch (e) {

      print("Profile load error: $e");

      setState(() {
        loading = false;
      });

    }

  }

  @override
  Widget build(BuildContext context) {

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

                    /// EDIT PROFILE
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

                    /// FOLLOW BUTTON
                    if (isOtherUser)
                      ElevatedButton(
                        onPressed: () async {

                          if (isFollowing) {

                            await FollowService.unfollowUser(
                              currentUserId,
                              widget.userId,
                            );

                            setState(() {
                              isFollowing = false;
                              followers--;
                            });

                          } else {

                            await FollowService.followUser(
                              currentUserId,
                              widget.userId,
                            );

                            setState(() {
                              isFollowing = true;
                              followers++;
                            });

                          }

                        },
                        child: Text(
                          isFollowing ? "Unfollow" : "Follow",
                        ),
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

                String url =
                    "http://127.0.0.1:5000${post["image"]?.toString() ?? ""}";

                bool isVideo =
                    url.endsWith(".mp4") ||
                    url.endsWith(".mov") ||
                    url.endsWith(".webm");

                return GestureDetector(
                  onTap: () {

                    showDialog(
                      context: context,
                      builder: (context) => PostViewModal(post),
                    );

                  },

                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),

                    child: Stack(
                      children: [

                        isVideo
                        ? Container(
                            color: Colors.black,
                            child: const Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          )
                        : Image.network(
                            url,
                            fit: BoxFit.cover,
                          ),

                        if(isVideo)
                        const Positioned(
                          right: 5,
                          top: 5,
                          child: Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                          ),
                        )

                      ],
                    ),
                  ),
                );
              },
            ),
          ),

        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/post_service.dart';
import '../widgets/video_post.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  String username = "";
  String profileImage = "";
  String userId = "";

  List posts = [];
  List savedPosts = [];

  @override
  void initState() {
    super.initState();
    loadUser();
    loadPosts();
  }

  /// LOAD USER
  Future loadUser() async {

    final user = await AuthService.getStoredUser();

    if (user != null) {
      setState(() {
        username = user["username"] ?? "";
        profileImage = user["profileImage"] ?? "";
        userId = user["_id"] ?? "";
      });
    }

  }

  /// LOAD POSTS
  Future loadPosts() async {

    final fetchedPosts = await PostService.getPosts();

    setState(() {
      posts = fetchedPosts;
    });

  }

  /// TOGGLE BOOKMARK
  void toggleBookmark(String postId) async {

    await PostService.bookmarkPost(postId);

    setState(() {

      if(savedPosts.contains(postId)){
        savedPosts.remove(postId);
      }else{
        savedPosts.add(postId);
      }

    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: Row(
        children: [

          /// LEFT SIDEBAR
          Container(
            width: 240,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "SocialApp",
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 40),

                sidebarItem(Icons.home, "Home"),
                sidebarItem(Icons.explore, "Explore"),
                sidebarItem(Icons.message, "Messages"),
                GestureDetector(
                  onTap: (){
                    Navigator.pushNamed(context, "/notifications");
                    },
                    child: sidebarItem(Icons.notifications, "Notifications"),
                ),
                /// BOOKMARK PAGE
                GestureDetector(
                  onTap: (){
                    Navigator.pushNamed(context,"/bookmarks");
                  },
                  child: sidebarItem(Icons.bookmark_border, "Bookmarks"),
                ),

                /// PROFILE
                GestureDetector(
                  onTap: () async {

                    await Navigator.pushNamed(context, "/profile");
                    loadUser();

                  },
                  child: sidebarItem(Icons.person_outline, "Profile"),
                ),

                const Spacer(),

                const Divider(),

                /// USER INFO
                Row(
                  children: [

                    CircleAvatar(
                      radius: 18,

                      backgroundImage: profileImage.isNotEmpty
                          ? NetworkImage(
                          "http://127.0.0.1:5000$profileImage?t=${DateTime.now().millisecondsSinceEpoch}")
                          : null,

                      child: profileImage.isEmpty
                          ? const Icon(Icons.person)
                          : null,
                    ),

                    const SizedBox(width: 10),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          username.isEmpty ? "User" : username,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),

                        Text(
                          username.isEmpty ? "@user" : "@$username",
                          style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey),
                        )

                      ],
                    )
                  ],
                )

              ],
            ),
          ),

          /// MAIN CONTENT
          Expanded(
            child: Center(
              child: Container(
                width: 600,
                padding: const EdgeInsets.all(30),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      "Home",
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 25),

                    /// STORIES
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [

                          storyCircle(username.isEmpty ? "You" : username, true),

                          ...posts.map((post) {

                            final user = post["user"];

                            return storyCircle(
                              user?["username"] ?? "User",
                              false,
                              image: user?["profileImage"],
                            );

                          }).toList(),

                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// POSTS
                    Expanded(
                      child: ListView(
                        children: [

                          /// STATIC DEMO POST
                          postCard(),

                          /// REAL POSTS
                          ...posts.map((post) {

                            bool isSaved = savedPosts.contains(post["_id"]);

                            String url =
                                "http://127.0.0.1:5000${post["image"] ?? ""}";

                            bool isVideo =
                                url.endsWith(".mp4") ||
                                url.endsWith(".mov") ||
                                url.endsWith(".webm");

                            return Container(
                              padding: const EdgeInsets.all(15),
                              margin: const EdgeInsets.only(bottom: 20),

                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  /// USER HEADER
                                  GestureDetector(
                                    onTap: () {

                                      Navigator.pushNamed(
                                        context,
                                        "/profile",
                                        arguments: post["user"]?["_id"],
                                      );

                                    },
                                    child: Row(
                                      children: [

                                        CircleAvatar(
                                          backgroundImage: NetworkImage(
                                            "http://127.0.0.1:5000${post["user"]?["profileImage"] ?? ""}",
                                          ),
                                        ),

                                        const SizedBox(width: 10),

                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [

                                            Text(
                                              post["user"]?["username"] ?? "User",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            const Text(
                                              "Just now",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),

                                          ],
                                        ),

                                        const Spacer(),

                                        const Icon(Icons.more_horiz)

                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 15),

                                  /// IMAGE / VIDEO
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: isVideo
                                        ? VideoPost(url)
                                        : Image.network(
                                      url,
                                      height: 300,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                  const SizedBox(height: 15),

                                  Row(
                                    children: [

                                      const Icon(Icons.favorite_border),
                                      const SizedBox(width: 15),

                                      const Icon(Icons.chat_bubble_outline),
                                      const SizedBox(width: 15),

                                      const Icon(Icons.send),

                                      const Spacer(),

                                      IconButton(
                                        icon: Icon(
                                          isSaved
                                              ? Icons.bookmark
                                              : Icons.bookmark_border,
                                        ),
                                        onPressed: (){
                                          toggleBookmark(post["_id"]);
                                        },
                                      ),

                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  Text(
                                    "${post["likes"]?.length ?? 0} likes",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    "${post["user"]?["username"] ?? ""} ${post["caption"] ?? ""}",
                                  ),

                                ],
                              ),
                            );

                          }).toList(),

                        ],
                      ),
                    )

                  ],
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }

  /// SIDEBAR ITEM
  Widget sidebarItem(IconData icon, String title) {

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),

      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 15),
          Text(title, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  /// STORY
  Widget storyCircle(String name, bool isAdd, {String? image}) {

    return Padding(
      padding: const EdgeInsets.only(right: 20),

      child: Column(
        children: [

          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[300],

            child: isAdd
                ? const Icon(Icons.add)
                : CircleAvatar(
              radius: 27,
              backgroundImage: NetworkImage(
                image != null
                    ? "http://127.0.0.1:5000$image"
                    : "https://i.pravatar.cc/150",
              ),
            ),
          ),

          const SizedBox(height: 6),

          Text(name, style: const TextStyle(fontSize: 12))

        ],
      ),
    );
  }

  /// STATIC POST CARD
  Widget postCard() {

    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: const [

              CircleAvatar(
                backgroundImage:
                NetworkImage("https://i.pravatar.cc/150"),
              ),

              SizedBox(width: 10),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text("alexg",
                      style: TextStyle(
                          fontWeight: FontWeight.bold)),

                  Text("2 hours ago",
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey)),

                ],
              ),

              Spacer(),

              Icon(Icons.more_horiz)

            ],
          ),

          const SizedBox(height: 15),

          Container(
            height: 300,
            width: double.infinity,

            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),

            child: const Center(child: Text("Post Image")),

          ),

          const SizedBox(height: 15),

          Row(
            children: const [

              Icon(Icons.favorite_border),
              SizedBox(width: 15),

              Icon(Icons.chat_bubble_outline),
              SizedBox(width: 15),

              Icon(Icons.send),

              Spacer(),

              Icon(Icons.bookmark_border),

            ],
          ),

          const SizedBox(height: 10),

          const Text("1.2k likes",
              style: TextStyle(fontWeight: FontWeight.bold)),

          const SizedBox(height: 5),

          const Text("alexg Exploring the city vibes today! 🏙️"),

        ],
      ),
    );
  }
}
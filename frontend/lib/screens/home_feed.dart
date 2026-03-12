import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';
import '../widgets/story_row.dart';
import '../widgets/video_post.dart';

class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key});

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {

  List posts = [];
  Map<String, TextEditingController> controllers = {};
  List savedPosts = [];

  String currentUserId = "";
  Map? user;

  @override
  void initState() {
    super.initState();
    loadUser();
    loadPosts();
  }

  void loadUser() async {
    final u = await AuthService.getStoredUser();
    if (u != null) {
      currentUserId = u["_id"]?.toString() ?? "";
      user = u;
    }
    setState(() {});
  }

  /// LOAD POSTS
  void loadPosts() async {
    final data = await PostService.getPosts();
    setState(() {
      posts = List.from(data);
    });
  }

  /// CREATE POST
  Future createPost() async {

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    String caption = "";

    await showDialog(
      context: context,
      builder: (context) {

        TextEditingController controller = TextEditingController();

        return AlertDialog(
          title: const Text("Add Caption"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: "Write caption...",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                caption = controller.text;
                Navigator.pop(context);
              },
              child: const Text("Post"),
            )
          ],
        );
      },
    );

    await PostService.createPost(
      picked,
      caption,
      currentUserId,
    );

    loadPosts();
  }

  /// LIKE POST
  void likePost(String id) async {
    await PostService.likePost(id, currentUserId);
    loadPosts();
  }

  /// DELETE POST
  void deletePost(String id) async {
    await PostService.deletePost(id);
    loadPosts();
  }

  /// SAVE POST
  void toggleSave(String id) {
    setState(() {
      if (savedPosts.contains(id)) {
        savedPosts.remove(id);
      } else {
        savedPosts.add(id);
      }
    });
  }

  /// ADD COMMENT
  void addComment(String postId) async {

    String text = controllers[postId]!.text;

    if (text.isEmpty) return;

    await PostService.commentPost(postId, text);

    controllers[postId]!.clear();

    loadPosts();
  }

  /// OPEN COMMENTS
  void openComments(String postId) {

    final post = posts.firstWhere((p) => p["_id"].toString() == postId);

    final postComments = post["comments"] is List ? post["comments"] : [];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Comments"),
        content: SizedBox(
          width: 350,
          height: 300,
          child: ListView.builder(
            itemCount: postComments.length,
            itemBuilder: (context, index) {

              final c = postComments[index];

              String username = "User";
              String? profile;
              String text = "";

              if (c is Map) {
                if (c["userId"] is Map) {
                  username = c["userId"]["username"]?.toString() ?? "User";
                  profile = c["userId"]["profileImage"]?.toString();
                }
                text = c["text"]?.toString() ?? "";
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    CircleAvatar(
                      radius: 15,
                      backgroundImage: profile != null
                          ? NetworkImage("http://127.0.0.1:5000$profile")
                          : null,
                      child: profile == null
                          ? const Icon(Icons.person, size: 15)
                          : null,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            username,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Text(text),

                        ],
                      ),
                    )

                  ],
                ),
              );

            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      padding: const EdgeInsets.all(30),
      color: Colors.grey[100],

      child: Center(
        child: SizedBox(
          width: 600,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  const Text(
                    "Home",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),

                  ElevatedButton(
                    onPressed: createPost,
                    child: const Text("Create Post"),
                  )

                ],
              ),

              const SizedBox(height: 20),

              /// STORIES
              const StoryRow(),

              const SizedBox(height: 20),

              /// POSTS
              Expanded(
                child: posts.isEmpty
                    ? const Center(child: Text("No posts yet"))
                    : ListView.builder(

                  itemCount: posts.length,

                  itemBuilder: (context, index) {

                    final post = posts[index];

                    final postId = post["_id"]?.toString() ?? "";

                    final likes = post["likes"] is List ? post["likes"] : [];
                    final comments = post["comments"] is List ? post["comments"] : [];

                    final isLiked = likes.contains(currentUserId);
                    final isSaved = savedPosts.contains(postId);

                    controllers.putIfAbsent(
                        postId,
                            () => TextEditingController());

                    final userMap = post["user"] is Map ? post["user"] : {};

                    final username = userMap["username"]?.toString() ?? "";
                    final profileImage = userMap["profileImage"]?.toString();
                    final userId = userMap["_id"]?.toString();

                    final imagePath = post["image"]?.toString() ?? "";
                    final imageUrl = "http://127.0.0.1:5000$imagePath";

                    return Container(

                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(15),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          /// HEADER
                          GestureDetector(
                            onTap: () {
                              if (userId != null) {
                                Navigator.pushNamed(
                                  context,
                                  "/profile",
                                  arguments: userId,
                                );
                              }
                            },
                            child: Row(
                              children: [

                                CircleAvatar(
                                  radius: 18,
                                  backgroundImage: profileImage != null
                                      ? NetworkImage(
                                      "http://127.0.0.1:5000$profileImage")
                                      : null,
                                  child: profileImage == null
                                      ? const Icon(Icons.person)
                                      : null,
                                ),

                                const SizedBox(width: 10),

                                Text(
                                  username,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),

                                const Spacer(),

                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => deletePost(postId),
                                )

                              ],
                            ),
                          ),

                          const SizedBox(height: 15),

                          /// IMAGE / VIDEO
                          Builder(
                            builder: (context) {

                              bool isVideo =
                                  imageUrl.endsWith(".mp4") ||
                                      imageUrl.endsWith(".mov") ||
                                      imageUrl.endsWith(".webm");

                              if (isVideo) {
                                return VideoPost(imageUrl);
                              } else {
                                return Image.network(imageUrl);
                              }

                            },
                          ),

                          /// ACTIONS
                          Row(
                            children: [

                              IconButton(
                                icon: Icon(
                                  isLiked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isLiked
                                      ? Colors.red
                                      : Colors.black,
                                ),
                                onPressed: () => likePost(postId),
                              ),

                              IconButton(
                                icon: const Icon(Icons.chat_bubble_outline),
                                onPressed: () {
                                  openComments(postId);
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.send),
                                onPressed: () {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                        content: Text("Post Shared")),
                                  );
                                },
                              ),

                              const Spacer(),

                              IconButton(
  icon: Icon(
    isSaved ? Icons.bookmark : Icons.bookmark_border,
  ),
  onPressed: () async {

    await PostService.bookmarkPost(post["_id"]);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Post saved")),
    );

  },
)

                            ],
                          ),

                          Text(
                            "${likes.length} likes",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),

                          const SizedBox(height: 5),

                          Text(post["caption"]?.toString() ?? ""),

                          const SizedBox(height: 10),

                          TextButton(
                            onPressed: () {
                              openComments(postId);
                            },
                            child: Text(
                                "View ${comments.length} comments"),
                          ),

                          Row(
                            children: [

                              Expanded(
                                child: TextField(
                                  controller: controllers[postId],
                                  decoration: const InputDecoration(
                                    hintText: "Add a comment...",
                                  ),
                                ),
                              ),

                              TextButton(
                                onPressed: () => addComment(postId),
                                child: const Text("Post"),
                              )

                            ],
                          )

                        ],
                      ),
                    );
                  },
                ),
              )

            ],
          ),
        ),
      ),
    );
  }
}
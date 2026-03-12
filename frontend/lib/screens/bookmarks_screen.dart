import 'package:flutter/material.dart';
import '../services/post_service.dart';
import '../widgets/video_post.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {

  List savedPosts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadSavedPosts();
  }

  void loadSavedPosts() async {

    final data = await PostService.getSavedPosts();

    setState(() {
      savedPosts = data;
      loading = false;
    });

  }

  /// REMOVE BOOKMARK
  void removeBookmark(String postId) async {

    await PostService.bookmarkPost(postId);

    setState(() {
      savedPosts.removeWhere((p) => p["_id"] == postId);
    });

  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    /// EMPTY STATE
    if (savedPosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [

            Icon(Icons.bookmark_border, size: 70, color: Colors.grey),

            SizedBox(height: 15),

            Text(
              "Save your favourite posts",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 5),

            Text(
              "Posts you bookmark will appear here",
              style: TextStyle(color: Colors.grey),
            )

          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          /// PAGE TITLE
          const Text(
            "Saved Posts",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold
            ),
          ),

          const SizedBox(height: 20),

          /// GRID
          Expanded(
            child: GridView.builder(

              itemCount: savedPosts.length,

              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),

              itemBuilder: (context, index) {

                final post = savedPosts[index];

                String url =
                    "http://127.0.0.1:5000${post["image"]}";

                bool isVideo =
                    url.endsWith(".mp4") ||
                    url.endsWith(".mov") ||
                    url.endsWith(".webm");

                return Stack(
                  children: [

                    /// CARD
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: isVideo
                          ? VideoPost(url)
                          : Image.network(
                              url,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                    ),

                    /// DELETE BUTTON
                    Positioned(
                      top: 8,
                      right: 8,

                      child: GestureDetector(
                        onTap: () {
                          removeBookmark(post["_id"]);
                        },

                        child: Container(
                          padding: const EdgeInsets.all(6),

                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),

                    /// VIDEO ICON
                    if (isVideo)
                      const Positioned(
                        bottom: 8,
                        right: 8,
                        child: Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),

                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
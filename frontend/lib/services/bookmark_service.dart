import 'package:flutter/material.dart';
import '../services/post_service.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {

  List posts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  Future loadBookmarks() async {

    final data = await PostService.getSavedPosts();

    setState(() {
      posts = data;
      loading = false;
    });

  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bookmarks"),
      ),

      body: GridView.builder(
        padding: const EdgeInsets.all(10),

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
    );
  }
}
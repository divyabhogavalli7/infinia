import 'package:flutter/material.dart';

class PostViewPage extends StatelessWidget {
  final Map post;

  const PostViewPage(this.post, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Post"),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// POST IMAGE
            Builder(
  builder: (context) {

    String url = "http://127.0.0.1:5000${post["image"]?.toString() ?? ""}";

    bool isVideo =
        url.endsWith(".mp4") ||
        url.endsWith(".mov") ||
        url.endsWith(".webm");

    if (isVideo) {

      return Container(
        color: Colors.black,
        child: const Center(
          child: Icon(
            Icons.play_circle_fill,
            color: Colors.white,
            size: 40,
          ),
        ),
      );

    } else {

      return Image.network(
        url,
        fit: BoxFit.cover,
      );

    }

  },
),
            const SizedBox(height: 10),

            /// ACTION BUTTONS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: const [
                  Icon(Icons.favorite_border, size: 28),
                  SizedBox(width: 15),
                  Icon(Icons.chat_bubble_outline, size: 28),
                  SizedBox(width: 15),
                  Icon(Icons.bookmark_border, size: 28),
                ],
              ),
            ),

            const SizedBox(height: 10),

            /// LIKES
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                "${post["likes"] ?? 0} likes",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(height: 5),

            /// CAPTION
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                post["caption"] ?? "",
                style: const TextStyle(fontSize: 15),
              ),
            ),

            const SizedBox(height: 20),

            /// COMMENT BOX
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  const Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Add a comment...",
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text("Post"),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

          ],
        ),
      ),
    );
  }
}
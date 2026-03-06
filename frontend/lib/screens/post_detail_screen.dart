import 'package:flutter/material.dart';
import '../services/post_service.dart';

class PostDetailScreen extends StatefulWidget {

  final Map post;
  final String userId;

  const PostDetailScreen({
    super.key,
    required this.post,
    required this.userId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {

  late Map post;

  @override
  void initState() {
    super.initState();
    post = widget.post;
  }

  @override
  Widget build(BuildContext context) {

    bool liked = post["likes"].contains(widget.userId);

    return Scaffold(

      backgroundColor: Colors.black.withOpacity(0.6),

      body: Center(
        child: Container(

          width: 500,
          padding: const EdgeInsets.all(15),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),

          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                /// CLOSE BUTTON
                Align(
                  alignment: Alignment.topRight,

                  child: IconButton(
                    icon: const Icon(Icons.close),

                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),

                /// IMAGE
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),

                  child: Image.network(

                    /// cache breaker for flutter web
                    "http://127.0.0.1:5000${post["image"]}?t=${DateTime.now().millisecondsSinceEpoch}",

                    height: 350,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(height: 10),

                /// ACTION BUTTONS
                Row(
                  children: [

                    /// LIKE BUTTON
                    IconButton(
                      icon: Icon(
                        liked
                            ? Icons.favorite
                            : Icons.favorite_border,

                        color: liked
                            ? Colors.red
                            : Colors.black,
                      ),

                      onPressed: () async {

                        final updatedPost =
                            await PostService.likePost(
                          post["_id"],
                          widget.userId,
                        );

                        if(updatedPost != null){
                          setState(() {
                            post = updatedPost;
                          });
                        }

                      },
                    ),

                    /// COMMENT
                    IconButton(
                      icon: const Icon(Icons.comment_outlined),
                      onPressed: () {},
                    ),

                    /// SHARE
                    IconButton(
                      icon: const Icon(Icons.send_outlined),
                      onPressed: () {},
                    ),

                    const Spacer(),

                    /// SAVE
                    IconButton(
                      icon: const Icon(Icons.bookmark_border),
                      onPressed: () {},
                    ),
                  ],
                ),

                /// LIKES COUNT
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),

                  child: Text(
                    "${post["likes"].length} likes",

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                /// CAPTION
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),

                  child: Text(
                    post["caption"] ?? "",
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
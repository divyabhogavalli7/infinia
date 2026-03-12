import 'package:flutter/material.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';
import '../widgets/video_post.dart';

class PostViewModal extends StatefulWidget {

  final Map post;

  const PostViewModal(this.post, {super.key});

  @override
  State<PostViewModal> createState() => _PostViewModalState();
}

class _PostViewModalState extends State<PostViewModal> {

  bool isLiked = false;
  bool isSaved = false;

  int likes = 0;

  List comments = [];

  TextEditingController commentController = TextEditingController();

  String userId = "";

  @override
  void initState() {
    super.initState();

    likes = widget.post["likes"]?.length ?? 0;

    if(widget.post["comments"] != null){
      comments = List.from(widget.post["comments"]);
    }

    loadUser();
  }

  void loadUser() async {
    final user = await AuthService.getStoredUser();
    if(user != null){
      userId = user["_id"];
    }
  }

  /// LIKE POST
  void likePost() async {

    await PostService.likePost(widget.post["_id"], userId);

    setState(() {

      if(isLiked){
        likes--;
      }else{
        likes++;
      }

      isLiked = !isLiked;

    });

  }

  /// SAVE POST
  void savePost() async {

    await PostService.bookmarkPost(widget.post["_id"]);

    setState(() {
      isSaved = !isSaved;
    });

  }

  /// OPEN COMMENTS POPUP
  void openComments(){

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        title: const Text("Comments"),

        content: SizedBox(
          width: 300,

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [

              /// COMMENT LIST
              if(comments.isNotEmpty)
              SizedBox(
                height: 200,
                child: ListView(
                  children: comments.map((c){
                    return Padding(
                      padding: const EdgeInsets.only(bottom:8),
                      child: Text(c.toString()),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height:10),

              /// COMMENT INPUT
              Row(
                children: [

                  Expanded(
                    child: TextField(
                      controller: commentController,
                      decoration: const InputDecoration(
                        hintText: "Add comment...",
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: (){

                      if(commentController.text.isEmpty) return;

                      setState(() {
                        comments.add(commentController.text);
                      });

                      commentController.clear();

                      Navigator.pop(context);
                    },
                    child: const Text("Post"),
                  )

                ],
              )

            ],
          ),
        ),
      ),
    );

  }

  @override
  Widget build(BuildContext context) {

    String url =
        "http://127.0.0.1:5000${widget.post["image"]?.toString() ?? ""}";

    bool isVideo =
        url.endsWith(".mp4") ||
        url.endsWith(".mov") ||
        url.endsWith(".webm");

    return Dialog(

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      child: ConstrainedBox(

        constraints: const BoxConstraints(
          maxWidth: 450,
        ),

        child: SingleChildScrollView(

          child: Column(

            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              /// CLOSE BUTTON
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: (){
                    Navigator.pop(context);
                  },
                ),
              ),

              /// IMAGE OR VIDEO
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),

                child: isVideo
                    ? VideoPost(url)
                    : Image.network(
                        "$url?t=${DateTime.now().millisecondsSinceEpoch}",
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),

              const SizedBox(height:10),

              /// ACTION BUTTONS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal:15),

                child: Row(
                  children: [

                    IconButton(
                      icon: Icon(
                        isLiked
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isLiked ? Colors.red : Colors.black,
                      ),
                      onPressed: likePost,
                    ),

                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline),
                      onPressed: openComments,
                    ),

                    IconButton(
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                      ),
                      onPressed: savePost,
                    ),

                  ],
                ),
              ),

              /// LIKES
              Padding(
                padding: const EdgeInsets.symmetric(horizontal:15),
                child: Text(
                  "$likes likes",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height:5),

              /// CAPTION
              Padding(
                padding: const EdgeInsets.symmetric(horizontal:15),
                child: Text(widget.post["caption"]?.toString() ?? ""),
              ),

              const SizedBox(height:15),

            ],
          ),
        ),
      ),
    );
  }
}
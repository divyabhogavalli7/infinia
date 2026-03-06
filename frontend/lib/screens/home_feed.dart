import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';

class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key});

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {

  List posts = [];
  Map<String,List<String>> comments = {};
  Map<String,TextEditingController> controllers = {};
  List savedPosts = [];

  String currentUserId = "";
  Map? user;

  @override
  void initState(){
    super.initState();
    loadUser();
    loadPosts();
  }

  void loadUser() async {
    final u = await AuthService.getStoredUser();
    if(u!=null){
      currentUserId = u["_id"];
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
  Future createPost() async{

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if(picked==null) return;

    String caption="";

    await showDialog(
      context: context,
      builder:(context){

        TextEditingController controller = TextEditingController();

        return AlertDialog(
          title: const Text("Add Caption"),

          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText:"Write caption...",
            ),
          ),

          actions:[
            TextButton(
              onPressed:(){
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
  void likePost(String id) async{
    await PostService.likePost(id, currentUserId);
    loadPosts();
  }

  /// DELETE POST
  void deletePost(String id) async{
    await PostService.deletePost(id);
    loadPosts();
  }

  /// SAVE POST
  void toggleSave(String id){
    setState(() {
      if(savedPosts.contains(id)){
        savedPosts.remove(id);
      }else{
        savedPosts.add(id);
      }
    });
  }

  /// ADD COMMENT
  void addComment(String postId){

    String text = controllers[postId]!.text;

    if(text.isEmpty) return;

    comments.putIfAbsent(postId,()=>[]);
    comments[postId]!.add(text);

    controllers[postId]!.clear();

    setState(() {});
  }

  /// OPEN COMMENT POPUP
  void openComments(String postId){
    if(comments[postId]==null) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Comments"),
        content: SizedBox(
          width: 300,
          child: ListView(
            shrinkWrap: true,
            children: comments[postId]!
                .map((c)=>Padding(
              padding: const EdgeInsets.only(bottom:8),
              child: Text(c),
            ))
                .toList(),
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
          width:600,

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
                        fontSize:24,
                        fontWeight:FontWeight.bold),
                  ),

                  ElevatedButton(
                    onPressed:createPost,
                    child: const Text("Create Post"),
                  )

                ],
              ),

              const SizedBox(height:20),

              /// POSTS
              Expanded(
                child: posts.isEmpty
                    ? const Center(child: Text("No posts yet"))
                    : ListView.builder(

                  itemCount: posts.length,

                  itemBuilder:(context,index){

                    final post = posts[index];

                    final isLiked =
                        post["likes"].contains(currentUserId);

                    final isSaved =
                        savedPosts.contains(post["_id"]);

                    controllers.putIfAbsent(
                        post["_id"],
                            ()=>TextEditingController());

                    return Container(

                      margin: const EdgeInsets.only(bottom:20),
                      padding: const EdgeInsets.all(15),

                      decoration: BoxDecoration(
                        color:Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [

                          /// POST HEADER
                          GestureDetector(
                            onTap: (){
                              Navigator.pushNamed(context,"/profile");
                            },
                            child: Row(
                              children: [

                                CircleAvatar(
                                  radius:18,
                                  backgroundImage: user?["profileImage"] != null
                                      ? NetworkImage(
                                      "http://127.0.0.1:5000${user?["profileImage"]}")
                                      : null,
                                  child: user?["profileImage"] == null
                                      ? const Icon(Icons.person)
                                      : null,
                                ),

                                const SizedBox(width:10),

                                Text(
                                  user?["name"] ?? "",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),

                                const Spacer(),

                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: ()=>deletePost(post["_id"]),
                                )

                              ],
                            ),
                          ),

                          const SizedBox(height:15),

                          /// IMAGE
                          Image.network(
                            Uri.encodeFull(
                                "http://127.0.0.1:5000${post["image"]}"
                            ),
                          ),

                          /// ACTION BUTTONS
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
                                onPressed:()=>likePost(post["_id"]),
                              ),

                              IconButton(
                                icon: const Icon(Icons.chat_bubble_outline),
                                onPressed:(){
                                  openComments(post["_id"]);
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.send),
                                onPressed:(){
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
                                  isSaved
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                ),
                                onPressed:()=>toggleSave(post["_id"]),
                              ),

                            ],
                          ),

                          Text(
                            "${post["likes"].length} likes",
                            style: const TextStyle(
                                fontWeight:FontWeight.bold),
                          ),

                          const SizedBox(height:5),

                          Text(post["caption"] ?? ""),

                          const SizedBox(height:10),

                          if(comments[post["_id"]] != null)
                            TextButton(
                              onPressed: (){
                                openComments(post["_id"]);
                              },
                              child: Text(
                                  "View ${comments[post["_id"]]!.length} comments"),
                            ),

                          Row(
                            children:[

                              Expanded(
                                child: TextField(
                                  controller: controllers[post["_id"]],
                                  decoration: const InputDecoration(
                                    hintText:"Add a comment...",
                                  ),
                                ),
                              ),

                              TextButton(
                                onPressed:()=>addComment(post["_id"]),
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
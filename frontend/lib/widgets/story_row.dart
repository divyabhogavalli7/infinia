import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/story_service.dart';
import '../services/auth_service.dart';
import '../widgets/story_video.dart';

class StoryRow extends StatefulWidget {
  const StoryRow({super.key});

  @override
  State<StoryRow> createState() => _StoryRowState();
}

class _StoryRowState extends State<StoryRow> {

  List stories = [];
  String userId = "";
  Map? myStory;

  @override
  void initState(){
    super.initState();
    loadUser();
    loadStories();
  }

  /// LOAD USER
  void loadUser() async {

    final u = await AuthService.getStoredUser();

    if(u != null){
      userId = u["_id"];
    }

    setState(() {});
  }

  /// LOAD STORIES
  void loadStories() async{

    final data = await StoryService.getStories();

    Map? mine;

    for(var s in data){
      if(s["user"]?["_id"] == userId){
        mine = s;
        break;
      }
    }

    setState(() {
      stories = data;
      myStory = mine;
    });

  }

  /// UPLOAD STORY
  void uploadStory() async{

    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if(picked == null) return;

    await StoryService.createStory(
      picked,
      userId,
    );

    loadStories();
  }

  /// DELETE STORY
  void deleteStory(String id) async{

    await StoryService.deleteStory(id);

    Navigator.pop(context);

    loadStories();
  }

  /// VIEW STORY
  void openStory(Map story){

    String url = "http://127.0.0.1:5000${story["image"]}";

    bool isVideo =
        url.endsWith(".mp4") ||
        url.endsWith(".mov") ||
        url.endsWith(".webm");

    showDialog(
      context: context,
      builder: (_) => Dialog(

        child: SizedBox(
          width: 350,
          height: 500,

          child: Stack(
            children: [

              Positioned.fill(
                child: isVideo
                    ? VideoPlayerWidget(url)
                    : Image.network(
                        url,
                        fit: BoxFit.cover,
                      ),
              ),

              /// CLOSE BUTTON
              Positioned(
                top:10,
                left:10,
                child: IconButton(
                  icon: const Icon(Icons.close,color: Colors.white),
                  onPressed: (){
                    Navigator.pop(context);
                  },
                ),
              ),

              /// DELETE BUTTON
              if(story["user"]?["_id"] == userId)
              Positioned(
                top:10,
                right:10,
                child: IconButton(
                  icon: const Icon(Icons.delete,color: Colors.white),
                  onPressed: (){
                    deleteStory(story["_id"]);
                  },
                ),
              )

            ],
          ),
        ),

      ),
    );

  }

  /// INSTAGRAM STORY CIRCLE
  Widget storyCircle(String image){

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Color(0xFFF58529),
            Color(0xFFFEDA77),
            Color(0xFFDD2A7B),
            Color(0xFF8134AF),
            Color(0xFF515BD4)
          ],
        ),
      ),

      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),

        child: CircleAvatar(
          radius: 28,
          backgroundImage: NetworkImage(image),
        ),
      ),
    );

  }

  @override
  Widget build(BuildContext context){

    return SizedBox(
      height: 110,

      child: ListView(
        scrollDirection: Axis.horizontal,

        children:[

          /// YOUR STORY
          GestureDetector(
            onTap: (){
              if(myStory != null){
                openStory(myStory!);
              }else{
                uploadStory();
              }
            },

            child: Padding(
              padding: const EdgeInsets.only(right:15),

              child: Column(
                children:[

                  Stack(
                    children: [

                      myStory != null
                          ? storyCircle(
                          "http://127.0.0.1:5000${myStory!["image"]}")
                          : const CircleAvatar(
                        radius:30,
                        backgroundColor: Colors.grey,
                        child: Icon(Icons.person,color: Colors.white),
                      ),

                      /// + BUTTON
                      Positioned(
                        bottom:0,
                        right:0,
                        child: Container(
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue,
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size:20,
                          ),
                        ),
                      )

                    ],
                  ),

                  const SizedBox(height:5),

                  const Text("Your Story")

                ],
              ),
            ),
          ),

          /// OTHER STORIES
          ...stories
              .where((story) => story["user"]?["_id"] != userId)
              .map((story){

            return GestureDetector(

              onTap: (){
                openStory(story);
              },

              child: Padding(
                padding: const EdgeInsets.only(right:15),

                child: Column(
                  children:[

                    storyCircle(
                      "http://127.0.0.1:5000${story["image"]}",
                    ),

                    const SizedBox(height:5),

                    Text(
                      story["user"]?["username"] ?? "",
                      style: const TextStyle(fontSize:12),
                    )

                  ],
                ),
              ),
            );

          }).toList()

        ],
      ),
    );

  }
}
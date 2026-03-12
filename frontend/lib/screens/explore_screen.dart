import 'package:flutter/material.dart';
import '../services/post_service.dart';
import 'engineering_page.dart';
import 'mbbs_page.dart';
import 'courses_screen.dart';   // ✅ ADDED

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {

  List posts = [];
  List filteredPosts = [];

  String searchText = "";

  List topics = [
    "Nutrition",
    "Health",
    "Education",
    "Social",
    "Politics",
    "Technology",
    "Sports"
  ];

  String selectedTopic = "";

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  void loadPosts() async {

    final data = await PostService.getPosts();

    setState(() {
      posts = data;
      filteredPosts = data;
    });

  }

  void searchPosts(String text) {

    searchText = text.toLowerCase();

    setState(() {

      filteredPosts = posts.where((post){

        final caption =
            (post["caption"] ?? "").toLowerCase();

        return caption.contains(searchText);

      }).toList();

    });

  }

  void filterTopic(String topic){

    /// ✅ OPEN COURSES PAGE WHEN EDUCATION IS CLICKED
    if(topic == "Education"){

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const CoursesScreen(),
        ),
      );

      return;
    }

    setState(() {

      if(selectedTopic == topic){
        selectedTopic = "";
        filteredPosts = posts;
        return;
      }

      selectedTopic = topic;

      filteredPosts = posts.where((post){

        final caption =
            (post["caption"] ?? "").toLowerCase();

        return caption.contains(topic.toLowerCase());

      }).toList();

    });

  }

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.all(20),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          /// TITLE
          const Text(
            "Explore",
            style: TextStyle(
              fontSize:24,
              fontWeight:FontWeight.bold
            ),
          ),

          const SizedBox(height:20),

          /// SEARCH BAR
          TextField(
            onChanged: searchPosts,
            decoration: InputDecoration(
              hintText: "Search posts...",
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          const SizedBox(height:15),

          /// TOPICS
          SizedBox(
            height:40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: topics.length,
              itemBuilder:(context,index){

                final topic = topics[index];

                return Padding(
                  padding: const EdgeInsets.only(right:10),

                  child: ChoiceChip(
                    label: Text(topic),
                    selected: selectedTopic == topic,
                    onSelected: (_){
                      filterTopic(topic);
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height:20),

          /// POSTS GRID
          Expanded(

            child: filteredPosts.isEmpty
                ? const Center(
                    child: Text("No posts found"),
                  )

                : GridView.builder(

                    itemCount: filteredPosts.length,

                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:3,
                      crossAxisSpacing:5,
                      mainAxisSpacing:5,
                    ),

                    itemBuilder:(context,index){

                      final post = filteredPosts[index];

                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),

                        child: Image.network(
                          "http://127.0.0.1:5000${post["image"]}",
                          fit: BoxFit.cover,
                        ),
                      );

                    },
                  ),
          )

        ],
      ),
    );
  }
}
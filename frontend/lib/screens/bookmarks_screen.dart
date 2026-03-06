import 'package:flutter/material.dart';
import '../services/post_service.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {

  List savedPosts = [];

  @override
  void initState() {
    super.initState();
    loadSaved();
  }

  void loadSaved() async{
    savedPosts = await PostService.getSavedPosts();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {

    return Container(
      padding: const EdgeInsets.all(30),
      child: ListView.builder(
        itemCount: savedPosts.length,
        itemBuilder:(context,index){

          final post = savedPosts[index];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children:[

              Image.network(
                "http://127.0.0.1:5000${post["image"]}"
              ),

              const SizedBox(height:10),

              Text(post["caption"] ?? ""),

              const SizedBox(height:30)

            ]
          );

        }
      ),
    );

  }
}
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPost extends StatefulWidget {

  final String url;

  const VideoPost(this.url,{super.key});

  @override
  State<VideoPost> createState() => _VideoPostState();
}

class _VideoPostState extends State<VideoPost> {

  late VideoPlayerController controller;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.network(widget.url)
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  Widget build(BuildContext context) {

    if (!controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return AspectRatio(
      aspectRatio: controller.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [

          VideoPlayer(controller),

          IconButton(
            icon: Icon(
              controller.value.isPlaying
                  ? Icons.pause
                  : Icons.play_arrow,
              size: 40,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {

                if (controller.value.isPlaying) {
                  controller.pause();
                } else {
                  controller.play();
                }

              });
            },
          )

        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
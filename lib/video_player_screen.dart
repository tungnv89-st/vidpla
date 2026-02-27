import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerScreen({
    super.key,
    required this.videoUrl,
  });

  @override
  State<VideoPlayerScreen> createState() =>
      _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  bool isLoading = true;
  String? errorText;

  @override
  void initState() {
    super.initState();
    _setupControllers();
  }

  void _setupControllers() async {
    try {
      _videoPlayerController =
          VideoPlayerController.networkUrl(
            Uri.parse(widget.videoUrl),
          );

      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        allowPlaybackSpeedChanging: true,
      );

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorText = "Không load được video: $e";
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator()
              : errorText != null
              ? Text(
            errorText!,
            style:
            const TextStyle(color: Colors.white),
          )
              : Chewie(
            controller: _chewieController!,
          ),
        ),
      ),
    );
  }
}
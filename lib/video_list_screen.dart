import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'video_player_screen.dart';

class VideoModel {
  final String name;
  final String url;

  VideoModel({
    required this.name,
    required this.url,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      name: json["name"] ?? "",
      url: json["url"] ?? "",
    );
  }
}

class VideoListScreen extends StatefulWidget {
  final String serverIp;

  const VideoListScreen({
    super.key,
    required this.serverIp,
  });

  @override
  State<VideoListScreen> createState() => _VideoListScreenState();
}

class _VideoListScreenState extends State<VideoListScreen> {
  List<VideoModel> videos = [];
  bool isLoading = true;

  // 👉 ĐỔI DOMAIN CỦA BẠN Ở ĐÂY
  // static const String baseUrl = "https://nonsacerdotally-propless-lula.ngrok-free.dev";
  late String baseUrl;

  @override
  void initState() {
    super.initState();
    baseUrl = "http://${widget.serverIp}:3000";
    loadVideos();
  }

  Future<void> loadVideos() async {
    try {
      final response =
      await http.get(Uri.parse("$baseUrl/api/videos"));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        final List data = jsonData["data"];

        setState(() {
          videos = data
              .map((item) =>
              VideoModel.fromJson(item))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error loading videos: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text("Danh sách Video"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : videos.isEmpty
          ? const Center(
        child: Text("Không có video"),
      )
          : RefreshIndicator(
        onRefresh: loadVideos,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(
              vertical: 12),
          itemCount: videos.length,
          itemBuilder:
              (context, index) {
            final video = videos[index];

            return Padding(
              padding:
              const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8),
              child: InkWell(
                borderRadius:
                BorderRadius.circular(
                    16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          VideoPlayerScreen(videoUrl: video.url),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius
                        .circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color:
                        Color(0x1A000000),
                        blurRadius: 12,
                        offset:
                        Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding:
                    const EdgeInsets
                        .all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration:
                          BoxDecoration(
                            color:
                            const Color(
                                0xFFEEF2FF),
                            borderRadius:
                            BorderRadius
                                .circular(
                                14),
                          ),
                          child:
                          const Icon(
                            Icons
                                .play_circle_fill,
                            size: 34,
                            color: Colors
                                .indigo,
                          ),
                        ),
                        const SizedBox(
                            width: 12),
                        Expanded(
                          child: Text(
                            video.name,
                            maxLines: 2,
                            overflow:
                            TextOverflow
                                .ellipsis,
                            style:
                            const TextStyle(
                              fontSize:
                              16,
                              fontWeight:
                              FontWeight
                                  .w600,
                            ),
                          ),
                        ),
                        const SizedBox(
                            width: 8),
                        const Icon(
                          Icons
                              .chevron_right,
                          color:
                          Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

// Widget baru yang terisolasi untuk menangani semua hal terkait video player.
class VideoPlayerCard extends StatefulWidget {
  final VideoPlayerController controller;

  const VideoPlayerCard({super.key, required this.controller});

  @override
  State<VideoPlayerCard> createState() => _VideoPlayerCardState();
}

class _VideoPlayerCardState extends State<VideoPlayerCard> {
  @override
  void initState() {
    super.initState();
    // Tambahkan listener untuk membangun ulang UI saat status berubah (play/pause/volume)
    widget.controller.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.zero, // Hapus margin agar pas dengan parent
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.grey[850], // Warna card yang gelap
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Area Video
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(
                aspectRatio: widget.controller.value.aspectRatio,
                child: VideoPlayer(widget.controller),
              ),
            ),
            const SizedBox(height: 8),
            // Kontrol Video (Play/Pause dan Volume)
            Row(
              children: [
                // Tombol Play/Pause
                IconButton(
                  icon: Icon(
                    widget.controller.value.isPlaying
                        ? Icons.pause
                        : Icons.play_arrow,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      widget.controller.value.isPlaying
                          ? widget.controller.pause()
                          : widget.controller.play();
                    });
                  },
                ),
                // Slider Volume
                const Text("Volume", style: TextStyle(color: Colors.white70)),
                Expanded(
                  child: Slider(
                    value: widget.controller.value.volume,
                    min: 0.0,
                    max: 1.0,
                    activeColor: Colors.green,
                    inactiveColor: Colors.white38,
                    onChanged: (volume) {
                      setState(() {
                        widget.controller.setVolume(volume);
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

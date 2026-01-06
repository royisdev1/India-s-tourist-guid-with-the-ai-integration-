import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/place.dart';

class HeritageDetailPage extends StatefulWidget {
  final Place place;

  const HeritageDetailPage({Key? key, required this.place}) : super(key: key);

  @override
  State<HeritageDetailPage> createState() => _HeritageDetailPageState();
}

class _HeritageDetailPageState extends State<HeritageDetailPage> {
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
    // Autoplay audio if available
    if (widget.place.soundUrl != null && widget.place.soundUrl!.isNotEmpty) {
      Future.microtask(() async {
        await _audioPlayer.play(UrlSource(widget.place.soundUrl!));
      });
    }
  }

  @override
  void dispose() {
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.place.name),
        backgroundColor: const Color(0xFF800000),
      ),
      body: Column(
        children: [
          Expanded(
            child: ModelViewer(
              backgroundColor: const Color.fromARGB(255, 238, 238, 238),
              src: widget.place.modelUrl ?? '',
              // ensure this is not null
              alt: "${widget.place.name} 3D Model",
              autoRotate: true,
              cameraControls: true,
              ar: true, // enable AR
              disableZoom: false,
            ),
          ),
          if (widget.place.soundUrl != null &&
              widget.place.soundUrl!.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () async {
                    await _audioPlayer.play(UrlSource(widget.place.soundUrl!));
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.pause),
                  onPressed: () async {
                    await _audioPlayer.pause();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.stop),
                  onPressed: () async {
                    await _audioPlayer.stop();
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}

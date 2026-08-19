import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../../utils/constants/colors.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerWidget({super.key, required this.videoUrl});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _videoController;
  late Future<void> _initializeVideoPlayerFuture;
  bool _isPlaying = false;
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.network(widget.videoUrl);
    _initializeVideoPlayerFuture = _videoController.initialize().then((_) {
      setState(() {});
    });
    _videoController.addListener(_videoListener);
  }

  void _videoListener() {
    if (_videoController.value.isPlaying != _isPlaying) {
      setState(() {
        _isPlaying = _videoController.value.isPlaying;
      });
    }
  }

  @override
  void dispose() {
    _videoController.removeListener(_videoListener);
    _videoController.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_videoController.value.isPlaying) {
        _videoController.pause();
      } else {
        _videoController.play();
      }
    });
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return GestureDetector(
            onTap: _togglePlayPause,
            onDoubleTap: _toggleFullscreen,
            child: _isFullscreen
                ? _buildFullscreenPlayer(context)
                : _buildNormalPlayer(context),
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
    );
  }

  Widget _buildNormalPlayer(BuildContext context) {
    return AspectRatio(
      aspectRatio: _videoController.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          VideoPlayer(_videoController),
          if (!_isPlaying) _buildPlayOverlay(),
          _buildVideoControls(),
        ],
      ),
    );
  }

  Widget _buildFullscreenPlayer(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: AspectRatio(
          aspectRatio: _videoController.value.aspectRatio,
          child: Stack(
            children: [
              VideoPlayer(_videoController),
              if (!_isPlaying) _buildPlayOverlay(),
              _buildVideoControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayOverlay() {
    return Container(
      color: Colors.black26,
      child: Center(
        child: Icon(
          Icons.play_arrow,
          size: 50,
          color: Colors.white.withOpacity(0.7),
        ),
      ),
    );
  }

  Widget _buildVideoControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Column(
        children: [
          VideoProgressIndicator(
            _videoController,
            allowScrubbing: true,
            colors: const VideoProgressColors(
              playedColor: TColors.primary,
              bufferedColor: TColors.grey,
              backgroundColor: TColors.darkGrey,
            ),
          ),
          Container(
            color: Colors.black54,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                  ),
                  onPressed: _togglePlayPause,
                ),
                Expanded(
                  child: Text(
                    '${_formatDuration(_videoController.value.position)} / '
                        '${_formatDuration(_videoController.value.duration)}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                    color: Colors.white,
                  ),
                  onPressed: _toggleFullscreen,
                  tooltip: _isFullscreen ? 'Exit fullscreen' : 'Enter fullscreen',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
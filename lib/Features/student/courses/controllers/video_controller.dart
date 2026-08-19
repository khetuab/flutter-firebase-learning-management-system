import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class VideoController extends GetxController {
  VideoPlayerController? videoPlayerController;
  final RxBool isInitialized = false.obs;
  final RxBool isPlaying = false.obs;
  final RxDouble videoProgress = 0.0.obs;
  final RxBool isVideoCompleted = false.obs;
  final RxBool isFullscreen = false.obs;
  final GlobalKey videoPlayerKey = GlobalKey();

  void initialize(String videoUrl) {
    videoPlayerController?.dispose();

    videoPlayerController = VideoPlayerController.network(videoUrl)
      ..initialize().then((_) {
        isInitialized.value = true;
        play();
        videoPlayerController?.addListener(_videoListener);
      });
  }

  void _videoListener() {
    if (videoPlayerController?.value.isInitialized ?? false) {
      final duration = videoPlayerController!.value.duration.inMilliseconds;
      if (duration > 0) {
        videoProgress.value = videoPlayerController!.value.position.inMilliseconds / duration;
      }
      isPlaying.value = videoPlayerController!.value.isPlaying;
      isVideoCompleted.value = videoPlayerController!.value.position >=
          videoPlayerController!.value.duration;
    }
  }

  void updateProgress(double newProgress) {
    if (!isInitialized.value || videoPlayerController == null) return;

    // Clamp the progress between 0 and 1
    newProgress = newProgress.clamp(0.0, 1.0);

    // Calculate new position
    final duration = videoPlayerController!.value.duration;
    if (duration.inMilliseconds == 0) return;

    final newPosition = duration * newProgress;

    // Update both the controller and our observable
    videoPlayerController!.seekTo(newPosition);
    videoProgress.value = newProgress;

    // If we were at the end and now seeking back, reset completion
    if (isVideoCompleted.value && newProgress < 0.99) {
      isVideoCompleted.value = false;
    }
  }

  void play() {
    if (videoPlayerController != null) {
      videoPlayerController!.play();
      isPlaying.value = true;
    }
  }

  void pause() {
    if (videoPlayerController != null) {
      videoPlayerController!.pause();
      isPlaying.value = false;
    }
  }

  void togglePlayPause() {
    if (isPlaying.value) {
      pause();
    } else {
      play();
    }
  }

  void seekTo(double progress) {
    if (videoPlayerController == null) return;

    final duration = videoPlayerController!.value.duration;
    if (duration.inMilliseconds == 0) return;

    final position = Duration(
      milliseconds: (progress * duration.inMilliseconds).toInt(),
    );
    videoPlayerController!.seekTo(position);
    videoProgress.value = progress;
  }

  void replayVideo() {
    if (videoPlayerController != null) {
      videoPlayerController!.seekTo(Duration.zero);
      play();
      isVideoCompleted.value = false;
    }
  }

  void toggleFullscreen() {
    if (!isInitialized.value) return;

    isFullscreen.toggle();

    if (isFullscreen.value) {
      // Enter fullscreen
      _enterFullscreen();
    } else {
      // Exit fullscreen
      _exitFullscreen();
    }
  }

  void _enterFullscreen() {
    // Hide status bar and navigation bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Set landscape orientation for fullscreen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Rebuild the UI for fullscreen
    update();
  }

  void _exitFullscreen() {
    // Show status bar and navigation bar
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    // Reset to portrait orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Rebuild the UI to exit fullscreen
    update();
  }

  String get currentPosition {
    if (!isInitialized.value) return '00:00';
    return videoPlayerController!.value.position.toString().split('.')[0];
  }

  String get totalDuration {
    if (!isInitialized.value) return '00:00';
    return videoPlayerController!.value.duration.toString().split('.')[0];
  }


  @override
  void onClose() {
    videoPlayerController?.removeListener(_videoListener);
    videoPlayerController?.dispose();
    super.onClose();
  }
}
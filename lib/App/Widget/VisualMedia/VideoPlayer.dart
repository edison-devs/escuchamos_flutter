import 'dart:async';
import 'package:escuchamos_flutter/App/Widget/VisualMedia/Icons.dart';
import 'package:escuchamos_flutter/Constants/Constants.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerWidget({Key? key, required this.videoUrl}) : super(key: key);

  @override
  _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _showControls = false;
  bool _isMuted = false;
  Timer? _timer;
  Timer? _hideControlsTimer;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.videoUrl)
      ..initialize().then((_) {
      })
      ..addListener(() {
        if (_controller.value.position >= _controller.value.duration) {
          _controller.seekTo(Duration.zero);
          _controller.pause(); // Cambiamos a pausa para que no reinicie automáticamente
        }
      });

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });

    if (_controller.value.isPlaying) {
      _hideControlsTimer?.cancel();
      _hideControlsTimer = Timer(Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showControls = false;
          });
        }
      });
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _isMuted ? _controller.setVolume(0) : _controller.setVolume(1);
    });
  }

  void _goFullScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FullScreenVideoPlayer(controller: _controller),
      ),
    );
  }

  void _playVideo() {
    setState(() {
      _controller.play();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hideControlsTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
            ),
            if (_showControls || !_controller.value.isPlaying)
              _buildControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        color: Colors.black54,
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 15.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_formatDuration(_controller.value.position)} / ${_formatDuration(_controller.value.duration)}',
                  style: const TextStyle(
                    color: AppColors.whiteapp,
                    fontSize: AppFond.subtitle,
                  ),
                  textScaleFactor: 1.0,
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        _isMuted ? MaterialIcons.volumeOff : MaterialIcons.volumeUp,
                        color: AppColors.whiteapp,
                        size: AppFond.iconMore,
                      ),
                      onPressed: _toggleMute,
                    ),
                    IconButton(
                      icon: Icon(
                        _controller.value.isPlaying
                            ? MaterialIcons.pause
                            : MaterialIcons.play,
                        color: AppColors.whiteapp,
                        size: AppFond.iconMore,
                      ),
                      onPressed: () {
                        setState(() {
                          _controller.value.isPlaying
                              ? _controller.pause()
                              : _controller.play();
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        MaterialIcons.fullscreen,
                        color: Colors.white,
                        size: AppFond.iconMore,
                      ),
                      onPressed: _goFullScreen,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            VideoProgressIndicator(
              _controller,
              allowScrubbing: true,
              padding: const EdgeInsets.all(0.0),
              colors: const VideoProgressColors(
                playedColor: AppColors.primaryBlue,
                bufferedColor: AppColors.greyLigth,
                backgroundColor: AppColors.whiteapp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes);
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}

class FullScreenVideoPlayer extends StatelessWidget {
  final VideoPlayerController controller;

  const FullScreenVideoPlayer({Key? key, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black54,
        onPressed: () => Navigator.of(context).pop(),
        child: const Icon(
          MaterialIcons.fullscreenExit,
          color: AppColors.whiteapp,
        ),
      ),
    );
  }
}

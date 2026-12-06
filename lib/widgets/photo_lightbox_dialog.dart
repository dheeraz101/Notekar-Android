import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/services/media_storage_service.dart';
import 'package:notekar/widgets/glass.dart';
import 'package:notekar/widgets/pressable_scale.dart';
import 'package:video_player/video_player.dart';

/// Apple HIG full-screen Photo Lightbox with interactive pan/zoom
/// and dark translucent backdrop.
class PhotoLightboxDialog extends StatefulWidget {
  const PhotoLightboxDialog({
    super.key,
    required this.p,
    this.imagePath,
    this.imagePaths,
    this.initialIndex = 0,
    this.imageBytes,
    this.assetPath,
    this.videoPath,
    this.videoDurationMs,
    this.videoThumbnailPath,
    this.title = 'Photo',
  });

  final Palette p;
  final String? imagePath;
  final List<String>? imagePaths;
  final int initialIndex;
  final Uint8List? imageBytes;
  final String? assetPath;
  final String? videoPath;
  final int? videoDurationMs;
  final String? videoThumbnailPath;
  final String title;

  static Future<void> show(
    BuildContext context, {
    required Palette p,
    String? imagePath,
    List<String>? imagePaths,
    int initialIndex = 0,
    Uint8List? imageBytes,
    String? assetPath,
    String? videoPath,
    int? videoDurationMs,
    String? videoThumbnailPath,
    String title = 'Photo',
  }) {
    HapticFeedback.lightImpact();
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss photo',
      barrierColor: Colors.black.withValues(alpha: 0.88),
      transitionDuration: const Duration(milliseconds: 220),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutQuart,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
      pageBuilder: (_, _, _) => PhotoLightboxDialog(
        p: p,
        imagePath: imagePath,
        imagePaths: imagePaths,
        initialIndex: initialIndex,
        imageBytes: imageBytes,
        assetPath: assetPath,
        videoPath: videoPath,
        videoDurationMs: videoDurationMs,
        videoThumbnailPath: videoThumbnailPath,
        title: title,
      ),
    );
  }

  @override
  State<PhotoLightboxDialog> createState() => _PhotoLightboxDialogState();
}

class _PhotoLightboxDialogState extends State<PhotoLightboxDialog>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final TransformationController _transformationController;
  late final AnimationController _zoomAnimationController;
  Animation<Matrix4>? _zoomAnimation;
  late int _currentIndex;
  final Map<int, File> _resolvedFiles = {};
  VideoPlayerController? _videoController;
  bool _isVideoMode = false;
  bool _isMuted = false;
  bool _videoError = false;
  bool _isLoading = true;
  bool _isZoomed = false;
  double _dragOffsetY = 0.0;
  TapDownDetails? _doubleTapDetails;

  List<String> get _effectivePaths {
    if (widget.imagePaths != null && widget.imagePaths!.isNotEmpty) {
      return widget.imagePaths!;
    }
    if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
      return [widget.imagePath!];
    }
    return const [];
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _transformationController = TransformationController();
    _transformationController.addListener(_onTransformationChanged);
    _zoomAnimationController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 240),
        )..addListener(() {
          if (_zoomAnimation != null) {
            _transformationController.value = _zoomAnimation!.value;
          }
        });
    if (widget.videoPath != null && widget.videoPath!.trim().isNotEmpty) {
      _isVideoMode = true;
      _initVideo();
    } else {
      _resolveImages();
    }
  }

  Future<void> _initVideo() async {
    try {
      final file = await MediaStorageService.instance.resolveFile(
        widget.videoPath,
      );
      if (!file.existsSync()) {
        if (mounted) {
          setState(() {
            _videoError = true;
            _isLoading = false;
          });
        }
        return;
      }
      final controller = VideoPlayerController.file(file);
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(1.0);
      await controller.play();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _videoController = controller;
      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error initializing video player: $e');
      if (mounted) {
        setState(() {
          _videoError = true;
          _isLoading = false;
        });
      }
    }
  }

  void _onTransformationChanged() {
    final isZoomed = _transformationController.value.getMaxScaleOnAxis() > 1.05;
    if (isZoomed != _isZoomed) {
      setState(() => _isZoomed = isZoomed);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _transformationController.removeListener(_onTransformationChanged);
    _zoomAnimationController.dispose();
    _pageController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    if (_zoomAnimationController.isAnimating) return;

    final isCurrentlyZoomed =
        _transformationController.value.getMaxScaleOnAxis() > 1.05;
    final beginMatrix = _transformationController.value;
    final endMatrix = isCurrentlyZoomed
        ? Matrix4.identity()
        : () {
            final position = _doubleTapDetails?.localPosition ?? Offset.zero;
            final matrix = Matrix4.identity();
            matrix.setEntry(0, 0, 2.5);
            matrix.setEntry(1, 1, 2.5);
            matrix.setEntry(0, 3, -position.dx * 1.5);
            matrix.setEntry(1, 3, -position.dy * 1.5);
            return matrix;
          }();

    _zoomAnimation = Matrix4Tween(begin: beginMatrix, end: endMatrix).animate(
      CurvedAnimation(
        parent: _zoomAnimationController,
        curve: Curves.easeOutCubic,
      ),
    );
    _zoomAnimationController.forward(from: 0.0);
  }

  Future<void> _resolveImages() async {
    if (widget.imageBytes != null || widget.assetPath != null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final paths = _effectivePaths;
    for (int i = 0; i < paths.length; i++) {
      try {
        final file = await MediaStorageService.instance.resolveFile(paths[i]);
        if (mounted) {
          _resolvedFiles[i] = file;
        }
      } catch (e) {
        debugPrint('Error resolving image $i: $e');
      }
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildSingleImage(int index, Palette p) {
    if (widget.imageBytes != null) {
      return Image.memory(
        widget.imageBytes!,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _buildError(p, null),
      );
    }
    if (widget.assetPath != null) {
      return Image.asset(
        widget.assetPath!,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _buildError(p, null),
      );
    }
    final file = _resolvedFiles[index];
    final path = index < _effectivePaths.length ? _effectivePaths[index] : null;
    if (file != null && file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _buildError(p, path),
      );
    }
    return _buildError(p, path);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final paths = _effectivePaths;
    final isMulti = paths.length > 1;

    final displayTitle = isMulti
        ? '${_currentIndex + 1} of ${paths.length}'
        : widget.title;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            // Centered Zoomable Photo(s) with drag-to-dismiss & double-tap zoom
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTapDown: (d) => _doubleTapDetails = d,
              onDoubleTap: _onDoubleTap,
              onVerticalDragUpdate: _isZoomed
                  ? null
                  : (details) {
                      setState(() {
                        _dragOffsetY =
                            (_dragOffsetY + (details.primaryDelta ?? 0.0))
                                .clamp(0.0, 300.0);
                      });
                    },
              onVerticalDragEnd: _isZoomed
                  ? null
                  : (details) {
                      if (_dragOffsetY > 100 ||
                          (details.primaryVelocity ?? 0.0) > 350) {
                        Navigator.maybePop(context);
                      } else {
                        setState(() => _dragOffsetY = 0.0);
                      }
                    },
              onVerticalDragCancel: _isZoomed
                  ? null
                  : () => setState(() => _dragOffsetY = 0.0),
              child: Transform.translate(
                offset: Offset(0, _dragOffsetY),
                child: Opacity(
                  opacity: (1.0 - (_dragOffsetY / 300.0)).clamp(0.2, 1.0),
                  child: Center(
                    child: _isLoading
                        ? CupertinoActivityIndicator(
                            radius: 14,
                            color: p.accent,
                          )
                        : _isVideoMode
                        ? _buildVideoPlayer(p)
                        : isMulti
                        ? PageView.builder(
                            controller: _pageController,
                            itemCount: paths.length,
                            physics: const BouncingScrollPhysics(),
                            onPageChanged: (i) {
                              HapticFeedback.selectionClick();
                              _transformationController.value =
                                  Matrix4.identity();
                              setState(() => _currentIndex = i);
                            },
                            itemBuilder: (ctx, i) {
                              return InteractiveViewer(
                                transformationController:
                                    _transformationController,
                                minScale: 0.8,
                                maxScale: 4.5,
                                clipBehavior: Clip.none,
                                child: Center(child: _buildSingleImage(i, p)),
                              );
                            },
                          )
                        : InteractiveViewer(
                            transformationController: _transformationController,
                            minScale: 0.8,
                            maxScale: 4.5,
                            clipBehavior: Clip.none,
                            child: Center(child: _buildSingleImage(0, p)),
                          ),
                  ),
                ),
              ),
            ),

            // Top Bar
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title pill
                  Glass(
                    p: p,
                    radius: 20,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isVideoMode
                              ? CupertinoIcons.video_camera_solid
                              : isMulti
                              ? CupertinoIcons.photo_on_rectangle
                              : CupertinoIcons.photo,
                          size: 14,
                          color: p.text2,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          displayTitle,
                          style: TextStyle(
                            color: p.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Close button
                  PressableScale(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          CupertinoIcons.xmark,
                          color: Colors.white,
                          size: 17,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Multi-Photo Bottom Dot Indicator
            if (isMulti)
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(paths.length, (i) {
                        final active = i == _currentIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 16 : 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayer(Palette p) {
    final controller = _videoController;
    if (_videoError || controller == null || !controller.value.isInitialized) {
      return _buildError(p, widget.videoPath);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 72),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio > 0
                    ? controller.value.aspectRatio
                    : 9 / 16,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (controller.value.isPlaying) {
                        controller.pause();
                      } else {
                        controller.play();
                      }
                    });
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(controller),
                      if (!controller.value.isPlaying)
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            CupertinoIcons.play_fill,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Glass(
            p: p,
            radius: 999,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: controller,
              builder: (context, val, _) {
                final pos = val.position;
                final dur = val.duration;
                final posStr =
                    '${pos.inMinutes}:${(pos.inSeconds % 60).toString().padLeft(2, '0')}';
                final durStr =
                    '${dur.inMinutes}:${(dur.inSeconds % 60).toString().padLeft(2, '0')}';
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        if (val.isPlaying) {
                          controller.pause();
                        } else {
                          controller.play();
                        }
                      },
                      child: Icon(
                        val.isPlaying
                            ? CupertinoIcons.pause_fill
                            : CupertinoIcons.play_fill,
                        color: p.text,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 150,
                      child: VideoProgressIndicator(
                        controller,
                        allowScrubbing: true,
                        padding: EdgeInsets.zero,
                        colors: VideoProgressColors(
                          playedColor: p.accent,
                          bufferedColor: p.text3.withValues(alpha: 0.35),
                          backgroundColor: p.surface3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$posStr / $durStr',
                      style: TextStyle(
                        color: p.text2,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _isMuted = !_isMuted;
                          controller.setVolume(_isMuted ? 0.0 : 1.0);
                        });
                      },
                      child: Icon(
                        _isMuted
                            ? CupertinoIcons.speaker_slash_fill
                            : CupertinoIcons.speaker_2_fill,
                        color: p.text,
                        size: 18,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(Palette p, String? path) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_triangle,
            size: 36,
            color: p.orange,
          ),
          const SizedBox(height: 12),
          Text(
            'Unable to load photo',
            style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
          ),
          if (widget.imagePath != null && widget.imagePath!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              widget.imagePath!,
              style: TextStyle(color: p.text3, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

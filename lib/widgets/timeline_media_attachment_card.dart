import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/services/media_storage_service.dart';
import 'package:notekar/widgets/photo_lightbox_dialog.dart';
import 'package:notekar/widgets/pressable_scale.dart';
import 'package:video_player/video_player.dart';

/// Twitter/X style photo attachment card for the Life Ledger history timeline.
///
/// Provides responsive full-width display with bounded height, smooth rounded corners,
/// multi-photo swipe carousel support (split by '|'), inline collapse/expand chevron,
/// and tap-to-open full-screen lightbox.
class TimelineMediaAttachmentCard extends StatefulWidget {
  const TimelineMediaAttachmentCard({
    super.key,
    required this.p,
    required this.imagePath,
    required this.isCollapsed,
    this.onToggleCollapse,
    this.compact = false,
    this.momentId,
    this.videoPath,
    this.videoDurationMs,
    this.videoThumbnailPath,
  });

  final Palette p;
  final String imagePath;
  final bool isCollapsed;
  final VoidCallback? onToggleCollapse;
  final bool compact;
  final int? momentId;
  final String? videoPath;
  final int? videoDurationMs;
  final String? videoThumbnailPath;

  static String formatDuration(int? durationMs) {
    if (durationMs == null || durationMs <= 0) return '0:00';
    final totalSeconds = (durationMs / 1000).round();
    final mins = totalSeconds ~/ 60;
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  static Widget buildCollapsedPill({
    required Palette p,
    List<String>? paths,
    String? imagePath,
    String? videoPath,
    int? videoDurationMs,
    required VoidCallback? onToggleCollapse,
    bool compact = false,
  }) {
    final list =
        paths ??
        (imagePath != null
            ? imagePath
                  .split('|')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList()
            : <String>[]);
    final hasVideo = videoPath != null && videoPath.trim().isNotEmpty;
    if (list.isEmpty && !hasVideo) return const SizedBox.shrink();
    final isMulti = list.length > 1;
    return PressableScale(
      onTap: () {
        HapticFeedback.selectionClick();
        onToggleCollapse?.call();
      },
      child: Container(
        height: compact ? 28 : 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: p.surface3.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(compact ? 8 : 10),
          border: Border.all(
            color: p.border.withValues(alpha: 0.5),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasVideo
                  ? CupertinoIcons.play_rectangle_fill
                  : (isMulti
                        ? CupertinoIcons.photo_on_rectangle
                        : CupertinoIcons.photo),
              size: compact ? 13 : 14,
              color: p.accent,
            ),
            if (hasVideo && videoDurationMs != null && videoDurationMs > 0) ...[
              const SizedBox(width: 5),
              Text(
                formatDuration(videoDurationMs),
                style: TextStyle(
                  color: p.text2,
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ] else if (isMulti) ...[
              const SizedBox(width: 5),
              Text(
                '${list.length}',
                style: TextStyle(
                  color: p.text2,
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(width: 6),
            Icon(
              CupertinoIcons.chevron_down,
              size: compact ? 11 : 12,
              color: p.text3,
            ),
          ],
        ),
      ),
    );
  }

  @override
  State<TimelineMediaAttachmentCard> createState() =>
      _TimelineMediaAttachmentCardState();
}

class _TimelineMediaAttachmentCardState
    extends State<TimelineMediaAttachmentCard> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  List<String> get _paths {
    return widget.imagePath
        .split('|')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final compact = widget.compact;
    final isCollapsed = widget.isCollapsed;
    final onToggleCollapse = widget.onToggleCollapse;
    final paths = _paths;
    final hasVideo =
        widget.videoPath != null && widget.videoPath!.trim().isNotEmpty;

    if (paths.isEmpty && !hasVideo) return const SizedBox.shrink();

    final isMulti = paths.length > 1;
    final borderRadius = BorderRadius.circular(compact ? 12 : 16);

    if (isCollapsed) {
      // Sleek icon-only collapsed horizontal preview strip
      return Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 2.0),
        child: Align(
          alignment: Alignment.centerLeft,
          child: TimelineMediaAttachmentCard.buildCollapsedPill(
            p: p,
            paths: paths,
            videoPath: widget.videoPath,
            videoDurationMs: widget.videoDurationMs,
            onToggleCollapse: onToggleCollapse,
            compact: compact,
          ),
        ),
      );
    }

    // Expanded Twitter/X Style Photo Card with generous height & full width
    final cardHeight = compact ? 180.0 : 230.0;

    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Container(
          width: double.infinity,
          height: cardHeight,
          decoration: BoxDecoration(
            color: p.surface2,
            borderRadius: borderRadius,
            border: Border.all(
              color: p.border.withValues(alpha: 0.6),
              width: 1.0,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasVideo)
                _buildVideoTile(context, p)
              else if (!isMulti)
                _buildSingleImageTile(context, paths.first, 0, paths)
              else
                PageView.builder(
                  controller: _pageController,
                  itemCount: paths.length,
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (i) {
                    HapticFeedback.selectionClick();
                    setState(() => _currentPage = i);
                  },
                  itemBuilder: (ctx, i) {
                    return _buildSingleImageTile(ctx, paths[i], i, paths);
                  },
                ),

              // Multi-Photo Page Indicator Pill
              if (isMulti)
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 0.6,
                      ),
                    ),
                    child: Text(
                      '${_currentPage + 1}/${paths.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),

              // Top-Right Glass Collapse Button
              if (onToggleCollapse != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: PressableScale(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onToggleCollapse();
                    },
                    child: Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 0.8,
                        ),
                      ),
                      child: const Icon(
                        CupertinoIcons.chevron_up,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSingleImageTile(
    BuildContext context,
    String path,
    int index,
    List<String> allPaths,
  ) {
    final p = widget.p;
    final resolvedFile = MediaStorageService.instance.resolveFileSync(path);

    return GestureDetector(
      onTap: () {
        if (allPaths.length > 1) {
          PhotoLightboxDialog.show(
            context,
            p: p,
            imagePaths: allPaths,
            initialIndex: index,
          );
        } else {
          PhotoLightboxDialog.show(context, p: p, imagePath: path);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Hero(
        tag: widget.momentId != null
            ? 'media_${widget.momentId}_$path'
            : 'media_$path',
        child: resolvedFile.path.isNotEmpty
            ? Image.file(
                resolvedFile,
                fit: BoxFit.cover,
                cacheWidth: 360,
                cacheHeight: 360,
                errorBuilder: (_, _, _) => _buildFallback(p),
              )
            : FutureBuilder<File>(
                future: MediaStorageService.instance.resolveFile(path),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.path.isNotEmpty) {
                    return Image.file(
                      snapshot.data!,
                      fit: BoxFit.cover,
                      cacheWidth: 360,
                      cacheHeight: 360,
                      errorBuilder: (_, _, _) => _buildFallback(p),
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CupertinoActivityIndicator(
                        radius: 10,
                        color: p.accent,
                      ),
                    );
                  }
                  return _buildFallback(p);
                },
              ),
      ),
    );
  }

  Widget _buildVideoTile(BuildContext context, Palette p) {
    return _InlineLoopingVideoCard(
      p: p,
      videoPath: widget.videoPath!,
      videoDurationMs: widget.videoDurationMs,
      videoThumbnailPath: widget.videoThumbnailPath,
      onOpenLightbox: () {
        PhotoLightboxDialog.show(
          context,
          p: p,
          videoPath: widget.videoPath,
          videoDurationMs: widget.videoDurationMs,
          videoThumbnailPath: widget.videoThumbnailPath,
          title: 'Capture Alive',
        );
      },
    );
  }

  Widget _buildFallback(Palette p) {
    return Container(
      color: p.surface3,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CupertinoIcons.photo, size: 28, color: p.text3),
            const SizedBox(height: 6),
            Text(
              'Attached Photo',
              style: TextStyle(color: p.text3, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

/// Muted, looping inline video preview card (GIF-style) with a >=48dp
/// Pause/Play capsule toggle, duration pill, and tap-to-lightbox support.
class _InlineLoopingVideoCard extends StatefulWidget {
  const _InlineLoopingVideoCard({
    required this.p,
    required this.videoPath,
    required this.onOpenLightbox,
    this.videoDurationMs,
    this.videoThumbnailPath,
  });

  final Palette p;
  final String videoPath;
  final int? videoDurationMs;
  final String? videoThumbnailPath;
  final VoidCallback onOpenLightbox;

  @override
  State<_InlineLoopingVideoCard> createState() =>
      _InlineLoopingVideoCardState();
}

class _InlineLoopingVideoCardState extends State<_InlineLoopingVideoCard> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  @override
  void didUpdateWidget(covariant _InlineLoopingVideoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoPath != widget.videoPath) {
      _disposeController();
      _initVideo();
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    final c = _controller;
    _controller = null;
    _isInitialized = false;
    c?.dispose();
  }

  Future<void> _initVideo() async {
    try {
      var resolved = MediaStorageService.instance.resolveFileSync(
        widget.videoPath,
      );
      if (resolved.path.isEmpty || !resolved.existsSync()) {
        resolved = await MediaStorageService.instance.resolveFile(
          widget.videoPath,
        );
      }
      if (!mounted) return;
      if (resolved.path.isEmpty || !resolved.existsSync()) {
        setState(() => _hasError = true);
        return;
      }

      final controller = VideoPlayerController.file(resolved);
      await controller.initialize();
      await controller.setVolume(0.0);
      await controller.setLooping(true);
      await controller.play();

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _isInitialized = true;
        _isPlaying = true;
        _hasError = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _hasError = true);
      }
    }
  }

  Future<void> _togglePlayPause() async {
    HapticFeedback.selectionClick();
    final c = _controller;
    if (c == null || !_isInitialized) return;
    if (c.value.isPlaying) {
      await c.pause();
      if (mounted) setState(() => _isPlaying = false);
    } else {
      await c.play();
      if (mounted) setState(() => _isPlaying = true);
    }
  }

  Widget _buildThumbnailOrFallback(Palette p) {
    final thumbPath = widget.videoThumbnailPath;
    if (thumbPath == null || thumbPath.isEmpty) {
      return _buildVideoFallback(p);
    }
    final resolvedThumb = MediaStorageService.instance.resolveFileSync(
      thumbPath,
    );
    if (resolvedThumb.path.isNotEmpty && resolvedThumb.existsSync()) {
      return Image.file(
        resolvedThumb,
        fit: BoxFit.cover,
        cacheWidth: 480,
        errorBuilder: (_, _, _) => _buildVideoFallback(p),
      );
    }
    return FutureBuilder<File>(
      future: MediaStorageService.instance.resolveFile(thumbPath),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data!.existsSync()) {
          return Image.file(
            snapshot.data!,
            fit: BoxFit.cover,
            cacheWidth: 480,
            errorBuilder: (_, _, _) => _buildVideoFallback(p),
          );
        }
        return _buildVideoFallback(p);
      },
    );
  }

  Widget _buildVideoFallback(Palette p) {
    return Container(
      color: p.surface3,
      child: Center(
        child: Icon(
          CupertinoIcons.video_camera,
          size: 36,
          color: p.text3.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final controller = _controller;
    final showVideo = _isInitialized && controller != null && !_hasError;

    return GestureDetector(
      onTap: widget.onOpenLightbox,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildThumbnailOrFallback(p),
          if (showVideo)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: controller.value.size.width > 0
                    ? controller.value.size.width
                    : 1,
                height: controller.value.size.height > 0
                    ? controller.value.size.height
                    : 1,
                child: VideoPlayer(controller),
              ),
            ),

          // Bottom-left duration pill
          Positioned(
            bottom: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 0.6,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    CupertinoIcons.video_camera_solid,
                    size: 12,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    TimelineMediaAttachmentCard.formatDuration(
                      widget.videoDurationMs,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom-right >=48dp hit-target Pause / Play capsule toggle
          Positioned(
            bottom: 2,
            right: 2,
            child: Semantics(
              button: true,
              label: _isPlaying ? 'Pause video' : 'Play video',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _togglePlayPause,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 0.8,
                        ),
                      ),
                      child: Icon(
                        _isPlaying
                            ? CupertinoIcons.pause_fill
                            : CupertinoIcons.play_fill,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

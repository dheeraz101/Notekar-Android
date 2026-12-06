import 'dart:ui' as ui;

import 'package:flutter/material.dart';

typedef NkShaderUniformSetter =
    void Function(ui.FragmentShader shader, Size size, double elapsedSeconds);

/// Safely loads and renders a [ui.FragmentProgram] using `Paint.shader`.
///
/// Compatible with both Skia and Impeller backends (never uses
/// `ImageFilter.shader`). Falls back cleanly to [fallback] or [child] if
/// shader compilation fails or is still loading.
class NkShaderSurface extends StatefulWidget {
  const NkShaderSurface({
    super.key,
    required this.assetPath,
    required this.uniformsSetter,
    this.animate = true,
    this.child,
    this.fallback,
  });

  final String assetPath;
  final NkShaderUniformSetter uniformsSetter;
  final bool animate;
  final Widget? child;
  final Widget? fallback;

  @override
  State<NkShaderSurface> createState() => _NkShaderSurfaceState();
}

class _NkShaderSurfaceState extends State<NkShaderSurface>
    with SingleTickerProviderStateMixin {
  static final Map<String, ui.FragmentProgram> _programCache = {};

  ui.FragmentProgram? _program;
  bool _loadFailed = false;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    );
    if (widget.animate) {
      _controller.repeat();
    }
    _loadProgram();
  }

  @override
  void didUpdateWidget(covariant NkShaderSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _loadFailed = false;
      _program = null;
      _loadProgram();
    }
    if (oldWidget.animate != widget.animate) {
      if (widget.animate) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  Future<void> _loadProgram() async {
    final cached = _programCache[widget.assetPath];
    if (cached != null) {
      if (mounted) {
        setState(() => _program = cached);
      }
      return;
    }
    try {
      final program = await ui.FragmentProgram.fromAsset(widget.assetPath);
      _programCache[widget.assetPath] = program;
      if (mounted) {
        setState(() => _program = program);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadFailed = true);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loadFailed || _program == null) {
      return widget.fallback ?? widget.child ?? const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final elapsed = _controller.value * 60.0;
        return CustomPaint(
          painter: _NkShaderPainter(
            program: _program!,
            elapsedSeconds: elapsed,
            uniformsSetter: widget.uniformsSetter,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _NkShaderPainter extends CustomPainter {
  const _NkShaderPainter({
    required this.program,
    required this.elapsedSeconds,
    required this.uniformsSetter,
  });

  final ui.FragmentProgram program;
  final double elapsedSeconds;
  final NkShaderUniformSetter uniformsSetter;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final shader = program.fragmentShader();
    try {
      uniformsSetter(shader, size, elapsedSeconds);
      final paint = Paint()..shader = shader;
      canvas.drawRect(Offset.zero & size, paint);
    } finally {
      shader.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _NkShaderPainter oldDelegate) {
    return oldDelegate.program != program ||
        oldDelegate.elapsedSeconds != elapsedSeconds;
  }
}

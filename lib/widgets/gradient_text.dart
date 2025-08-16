import 'package:flutter/material.dart';

class GradientText extends StatefulWidget {
  final String text;
  final TextStyle textStyle;

  const GradientText({
    super.key,
    required this.text,
    required this.textStyle,
  });

  @override
  State<GradientText> createState() => _GradientTextState();
}

class _GradientTextState extends State<GradientText> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;
  double _maxScrollExtent = 1.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollPosition);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        setState(() {
          _maxScrollExtent = _scrollController.position.maxScrollExtent;
        });
      }
    });
  }

  void _updateScrollPosition() {
    if (_scrollController.hasClients) {
      setState(() {
        _scrollOffset = _scrollController.offset;
        _maxScrollExtent = _scrollController.position.maxScrollExtent;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollPosition);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final visibleWidth = constraints.maxWidth;
        final fadeWidth = visibleWidth * 0.15;

        return ClipRect(
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              final textPainter = TextPainter(
                text: TextSpan(text: widget.text, style: widget.textStyle),
                maxLines: 1,
                textDirection: TextDirection.ltr,
              )..layout();

              final textWidth = textPainter.width;
              final scrollProgress = _maxScrollExtent > 0
                  ? (_scrollOffset / _maxScrollExtent).clamp(0.0, 1.0)
                  : 0.0;

              const leftEdgePosition = 0.0;
              final fadeWidthRatio = fadeWidth / bounds.width;

              final leftFadeEnd = fadeWidthRatio * (scrollProgress * 0.8);
              final rightFadeStart = textWidth > visibleWidth
                  ? 1.0 - (fadeWidthRatio * (1.0 - scrollProgress) * 0.8)
                  : 1.0;

              const rightEdgePosition = 1.0;

              return LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: const [
                  Colors.transparent,
                  Colors.black,
                  Colors.black,
                  Colors.transparent,
                ],
                stops: [
                  leftEdgePosition,
                  leftFadeEnd,
                  rightFadeStart,
                  rightEdgePosition,
                ],
              ).createShader(bounds);
            },
            blendMode: BlendMode.dstIn,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: Text(
                widget.text,
                style: widget.textStyle,
              ),
            ),
          ),
        );
      },
    );
  }
}

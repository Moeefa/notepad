import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_app/widgets/gradient_text.dart';

class NoteCard extends StatefulWidget {
  final Note note;
  final GestureTapCallback? onTap;
  final GestureLongPressCallback? onLongPress;

  const NoteCard({
    super.key,
    required this.note,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _curvedAnimation;
  late Animation<double> _animation;
  final GlobalKey _cardKey = GlobalKey();
  OverlayEntry? _noteOverlayEntry;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _curvedAnimation = CurvedAnimation(
      parent: _animationController,
      curve: const Cubic(0.34, 1.46, 0.64, 1),
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(_curvedAnimation);

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        Future.delayed(const Duration(milliseconds: 50), () {
          if (!_isExpanded) _removeOverlay();
        });
      }
    });
  }

  @override
  void dispose() {
    _removeOverlay();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    if (_animationController.isAnimating) return;

    if (_isExpanded) {
      _animationController.reverse().then((_) {
        setState(() => _isExpanded = false);
        _removeOverlay();
      });
    } else {
      _createOverlay();
      setState(() => _isExpanded = true);
      _animationController.forward();
    }
  }

  void _createOverlay() {
    final renderBox = _cardKey.currentContext!.findRenderObject() as RenderBox;
    final cardSize = renderBox.size;
    final cardPosition = renderBox.localToGlobal(Offset.zero);

    final safeWidth = max(0, MediaQuery.of(context).size.width - 32);
    final safeHeight = max(0, MediaQuery.of(context).size.height * 0.85);

    _noteOverlayEntry?.remove();
    _noteOverlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            ModalBarrier(
              color: Colors.black.withOpacity(0.5),
              dismissible: false,
            ),
            Material(
              color: Colors.transparent,
              child: GestureDetector(
                onTap: _toggleExpand,
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    final rect = RectTween(
                      begin: Rect.fromLTWH(
                        cardPosition.dx,
                        cardPosition.dy,
                        cardSize.width,
                        cardSize.height,
                      ),
                      end: Rect.fromLTWH(
                        16,
                        MediaQuery.of(context).size.height * 0.1,
                        safeWidth.toDouble(),
                        safeHeight.toDouble(),
                      ),
                    ).evaluate(_animation);

                    final blurValue =
                        Tween<double>(begin: 0, end: 4).evaluate(_animation);

                    return Stack(
                      children: [
                        Positioned.fill(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(
                              sigmaX: blurValue,
                              sigmaY: blurValue,
                            ),
                            child: Container(),
                          ),
                        ),
                        if (rect != null)
                          Positioned.fromRect(
                            rect: rect,
                            child: Container(
                              decoration: BoxDecoration(
                                color: widget.note.color,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: Theme.of(context)
                                      .dividerColor
                                      .withOpacity(0.3),
                                ),
                              ),
                              child: Scaffold(
                                backgroundColor: Colors.transparent,
                                body: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      GradientText(
                                        text: widget.note.title,
                                        textStyle: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 24,
                                          color: widget.note.textColor,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        widget.note.timeAgo,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: widget.note.textColor
                                              ?.withOpacity(0.6),
                                        ),
                                      ),
                                      Divider(
                                          color: Theme.of(context)
                                              .dividerColor
                                              .withOpacity(0.3)),
                                      Expanded(
                                        child: SingleChildScrollView(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          child: Text(
                                            widget.note.content,
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: widget.note.textColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_noteOverlayEntry!);
  }

  void _removeOverlay() {
    _noteOverlayEntry?.remove();
    _noteOverlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleExpand,
      onLongPress: widget.onLongPress,
      child: Visibility(
        visible: !_isExpanded,
        child: Container(
          key: _cardKey,
          decoration: BoxDecoration(
            color: widget.note.color,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Theme.of(context).dividerColor.withOpacity(0.3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GradientText(
                  text: widget.note.title,
                  textStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: widget.note.textColor,
                  ),
                ),
                Divider(color: Theme.of(context).dividerColor.withOpacity(0.3)),
                Text(
                  widget.note.content,
                  style: TextStyle(fontSize: 14, color: widget.note.textColor),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Note {
  final String title;
  final String content;
  final Color color;
  final Color? textColor;
  final String timeAgo;

  static final List<Color> noteColors = [
    Colors.white,
    Colors.red.shade100,
    Colors.yellow.shade100,
    Colors.green.shade100,
    Colors.blue.shade100,
    Colors.purple.shade100,
  ];

  Note({
    required this.title,
    required this.content,
    required this.timeAgo,
    this.textColor = Colors.black,
    Color? color,
  }) : color = color != null && noteColors.contains(color)
            ? color
            : noteColors[Random().nextInt(noteColors.length)];
}

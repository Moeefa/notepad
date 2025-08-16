import 'dart:ui';

import 'package:flutter/material.dart';

class NotePopup extends StatefulWidget {
  final VoidCallback onClose;

  const NotePopup({
    super.key,
    required this.onClose,
  });

  @override
  State<NotePopup> createState() => _NotePopupState();
}

class _NotePopupState extends State<NotePopup> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _blurAnimation;
  late Animation<double> _opacityAnimation;
  late AnimationController _editAnimationController;
  late Animation<Rect?> _editRectAnimation;
  late Animation<double> _editRotationAnimation;
  late Animation<double> _editFadeAnimation;

  Color selectedColor = Colors.white;
  List<String> selectedTags = [];
  final GlobalKey _editKey = GlobalKey();
  OverlayEntry? _editingOverlay;

  final double containerRotation = -0.05;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Cubic(0.34, 1.46, 0.64, 1),
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _blurAnimation = Tween<double>(begin: 0, end: 16).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _editAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _editRotationAnimation =
        Tween<double>(begin: containerRotation, end: 0).animate(
      CurvedAnimation(
        parent: _editAnimationController,
        curve: const Cubic(0.34, 1.46, 0.64, 1),
      ),
    );

    _editFadeAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _editAnimationController,
        curve: Curves.easeIn,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _editAnimationController.dispose();
    super.dispose();
  }

  void _closePopup() {
    _animationController.reverse().then((_) {
      widget.onClose();
    });
  }

  void _saveNote() {
    // TODO: Save note
    _closePopup();
  }

  void _openEditNotePopup() {
    final RenderBox box =
        _editKey.currentContext?.findRenderObject() as RenderBox;
    final size = box.size;

    final Offset topLeft = box.localToGlobal(Offset.zero);
    final Offset topRight = box.localToGlobal(Offset(size.width, 0));
    final Offset bottomLeft = box.localToGlobal(Offset(0, size.height));
    final Offset bottomRight =
        box.localToGlobal(Offset(size.width, size.height));

    double left = [topLeft.dx, topRight.dx, bottomLeft.dx, bottomRight.dx]
        .reduce((min, value) => value < min ? value : min);
    double top = [topLeft.dy, topRight.dy, bottomLeft.dy, bottomRight.dy]
        .reduce((min, value) => value < min ? value : min);
    double right = [topLeft.dx, topRight.dx, bottomLeft.dx, bottomRight.dx]
        .reduce((max, value) => value > max ? value : max);
    double bottom = [topLeft.dy, topRight.dy, bottomLeft.dy, bottomRight.dy]
        .reduce((max, value) => value > max ? value : max);

    final centerX = (left + right) / 2;
    final centerY = (top + bottom) / 2;

    final startRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: size.width,
      height: size.height,
    );

    final endRect = Rect.fromLTWH(
      16,
      MediaQuery.of(context).size.height * 0.1,
      MediaQuery.of(context).size.width - 32,
      MediaQuery.of(context).size.height * 0.7,
    );

    _editingOverlay?.remove();

    _editRectAnimation =
        RectTween(begin: startRect, end: endRect).animate(CurvedAnimation(
      parent: _editAnimationController,
      curve: const Cubic(0.34, 1.46, 0.64, 1),
    ));

    _editingOverlay = OverlayEntry(
      builder: (context) {
        return AnimatedBuilder(
          animation: Listenable.merge(
              [_editRectAnimation, _editRotationAnimation, _editFadeAnimation]),
          builder: (context, child) {
            final rect = _editRectAnimation.value;
            final rotation = _editRotationAnimation.value;
            final opacity = _editFadeAnimation.value;
            return Stack(
              children: [
                ModalBarrier(
                  color: Colors.black.withOpacity(0.5 * opacity),
                  onDismiss: _closeEditOverlay,
                ),
                if (rect != null)
                  Positioned.fromRect(
                    rect: rect,
                    child: Transform.rotate(
                      angle: rotation,
                      alignment: Alignment.center,
                      child: Opacity(
                        opacity: 1,
                        child: Material(
                          color: Colors.transparent,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: Colors.black.withOpacity(0.05),
                              ),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: Container(
                              decoration: BoxDecoration(
                                color: selectedColor,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: Colors.black.withOpacity(0.05),
                                ),
                              ),
                              child: const Center(
                                child: Text('Editing...',
                                    style: TextStyle(color: Colors.black)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
    Overlay.of(context).insert(_editingOverlay!);
    _editAnimationController.forward();
  }

  void _closeEditOverlay() {
    _editAnimationController.reverse().then((_) {
      _editingOverlay?.remove();
      _editingOverlay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDarkMode ? Colors.grey[300] : Colors.grey[800];
    final hintColor = isDarkMode ? Colors.grey[500] : Colors.grey[400];

    List<Color> noteColors = [
      Colors.white,
      Colors.red.shade100,
      Colors.yellow.shade100,
      Colors.green.shade100,
      Colors.blue.shade100,
      Colors.purple.shade100,
    ];

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          GestureDetector(
            onTap: _closePopup,
            child: Container(color: Colors.transparent),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: _blurAnimation.value,
                    sigmaY: _blurAnimation.value,
                  ),
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    alignment: Alignment.bottomCenter,
                    child: Opacity(
                      opacity: _opacityAnimation.value,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.rotate(
                            angle: containerRotation,
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: GestureDetector(
                                  onTap: _openEditNotePopup,
                                  child: Container(
                                    key: _editKey,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(28),
                                      border: Border.all(
                                        color: Colors.black.withOpacity(0.05),
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(6),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: selectedColor,
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: Colors.black.withOpacity(0.05),
                                        ),
                                      ),
                                      child: const Padding(
                                        padding: EdgeInsets.all(26.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.add_box_rounded,
                                                  color: Colors.black,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Clique para editar',
                                                  style: TextStyle(
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: Theme.of(context)
                                    .dividerColor
                                    .withOpacity(0.3),
                              ),
                            ),
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Cor da nota',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.close_rounded,
                                          color: textColor),
                                      onPressed: _closePopup,
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: noteColors.map((color) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6.0),
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            selectedColor = color;
                                          });
                                        },
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: selectedColor == color
                                                  ? Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                  : Colors.transparent,
                                              width: 1,
                                            ),
                                          ),
                                          child: Container(
                                            margin: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                              color: color,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Etiqueta',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Wrap(
                                          spacing: 8.0,
                                          runSpacing: -6.0,
                                          children: [
                                            'Trabalho',
                                            'Estudo',
                                            'Pessoal',
                                            'Urgente',
                                          ].map((tag) {
                                            return ChoiceChip(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(32),
                                                side: BorderSide(
                                                  color: Theme.of(context)
                                                      .dividerColor
                                                      .withOpacity(0.3),
                                                ),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 0.0,
                                                      horizontal: 4.0),
                                              label: Text(tag),
                                              selectedColor: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                              showCheckmark: false,
                                              selected:
                                                  selectedTags.contains(tag),
                                              onSelected: (selected) {
                                                setState(() {
                                                  if (selected) {
                                                    selectedTags.add(tag);
                                                  } else {
                                                    selectedTags.remove(tag);
                                                  }
                                                });
                                              },
                                            );
                                          }).toList(),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      onPressed: _closePopup,
                                      child: Text(
                                        'Cancelar',
                                        style: TextStyle(color: hintColor),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    ElevatedButton(
                                      onPressed: _saveNote,
                                      style: ElevatedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(28),
                                        ),
                                        shadowColor: Colors.transparent,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20, vertical: 12),
                                      ),
                                      child: const Text('Salvar'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

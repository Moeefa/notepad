import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:icon_decoration/icon_decoration.dart';
import 'dart:math';
import 'note_popup.dart';

class PopupMenu extends StatefulWidget {
  final VoidCallback onClose;
  final Function(String option)? onOptionSelected;

  const PopupMenu({
    super.key,
    required this.onClose,
    this.onOptionSelected,
  });

  @override
  State<PopupMenu> createState() => _PopupMenuState();
}

class _PopupMenuState extends State<PopupMenu> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _sizeAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _blurAnimation;
  late AnimationController _optionController;
  late Animation<double> _optionScaleAnimation;

  bool _showLabels = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _sizeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Cubic(0.34, 1.46, 0.64, 1),
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _rotationAnimation = Tween<double>(begin: 0, end: 0.125).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutBack,
      ),
    );

    _blurAnimation = Tween<double>(begin: 0, end: 4).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _optionController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _optionScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _optionController,
        curve: const Cubic(0.34, 1.46, 0.64, 1),
      ),
    );

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _optionController.forward();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  void _closePopup() {
    _animationController.reverse().then((_) {
      widget.onClose();
    });
  }

  void _handleOptionSelected(String option) {
    widget.onOptionSelected?.call(option);

    switch (option) {
      case 'Nota':
        showGeneralDialog(
          context: context,
          barrierDismissible: true,
          barrierLabel: 'Close Popup',
          transitionBuilder: (context, anim1, anim2, child) =>
              FadeTransition(opacity: anim1, child: child),
          pageBuilder: (context, _, __) {
            return Scaffold(
              backgroundColor: Colors.transparent,
              body: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    child: NotePopup(
                      onClose: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ),
            );
          },
        );
        break;
      case 'URL':
        // TODO: Implement URL Popup
        break;
      case 'Voz':
        // TODO: Implement Voice Popup
        break;
      case 'Imagem':
        // TODO: Implement Image Popup
        break;
      case 'Contato':
        // TODO: Implement Contact Popup
        break;
      default:
        break;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _optionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final mq = MediaQuery.of(context);

    return SizedBox(
      width: mq.size.width,
      height: mq.size.height,
      child: Stack(
        children: [
          GestureDetector(
            onTap: _closePopup,
            child: Container(color: Colors.transparent),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: _blurAnimation.value,
                    sigmaY: _blurAnimation.value,
                  ),
                  child: FadeTransition(
                    opacity: _opacityAnimation,
                    child: Transform.scale(
                      scale: _sizeAnimation.value,
                      alignment: Alignment.bottomRight,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          width: mq.size.width * _sizeAnimation.value,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondary,
                            border: Border.all(
                                color: Theme.of(context)
                                    .dividerColor
                                    .withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context)
                                    .shadowColor
                                    .withOpacity(0.1),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        MenuOption(
                                          icon: Icons.link_rounded,
                                          label: 'URL',
                                          showLabels: _showLabels,
                                          onPressed: () =>
                                              _handleOptionSelected('URL'),
                                          optionController: _optionController,
                                          optionScaleAnimation:
                                              _optionScaleAnimation,
                                          getInitialOffset: _getInitialOffset,
                                        ),
                                        MenuOption(
                                          icon: Icons.image_rounded,
                                          label: 'Imagem',
                                          showLabels: _showLabels,
                                          onPressed: () =>
                                              _handleOptionSelected('Imagem'),
                                          optionController: _optionController,
                                          optionScaleAnimation:
                                              _optionScaleAnimation,
                                          getInitialOffset: _getInitialOffset,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        MenuOption(
                                          icon: Icons.mic_rounded,
                                          label: 'Voz',
                                          showLabels: _showLabels,
                                          onPressed: () =>
                                              _handleOptionSelected('Voz'),
                                          optionController: _optionController,
                                          optionScaleAnimation:
                                              _optionScaleAnimation,
                                          getInitialOffset: _getInitialOffset,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        MenuOption(
                                          icon: Icons.note_rounded,
                                          label: 'Nota',
                                          showLabels: _showLabels,
                                          onPressed: () =>
                                              _handleOptionSelected('Nota'),
                                          optionController: _optionController,
                                          optionScaleAnimation:
                                              _optionScaleAnimation,
                                          getInitialOffset: _getInitialOffset,
                                        ),
                                        MenuOption(
                                          icon: Icons.person_rounded,
                                          label: 'Contato',
                                          showLabels: _showLabels,
                                          onPressed: () =>
                                              _handleOptionSelected('Contato'),
                                          optionController: _optionController,
                                          optionScaleAnimation:
                                              _optionScaleAnimation,
                                          getInitialOffset: _getInitialOffset,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: isDarkMode
                                          ? Colors.grey[900]
                                          : Colors.white,
                                      border: Border.all(
                                        color: Theme.of(context)
                                            .dividerColor
                                            .withOpacity(0.3),
                                      ),
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          'Mostrar legenda',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        SizedBox(
                                          height: 24,
                                          child: FittedBox(
                                            fit: BoxFit.cover,
                                            child: Switch(
                                              value: _showLabels,
                                              onChanged: (value) {
                                                setState(() {
                                                  _showLabels = value;
                                                });
                                              },
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  RotationTransition(
                                    turns: _rotationAnimation,
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.add_circle_rounded,
                                        color: isDarkMode
                                            ? Colors.grey[400]
                                            : Colors.grey,
                                      ),
                                      onPressed: _closePopup,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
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

  Offset _getInitialOffset(String label) {
    switch (label) {
      case 'Nota': // bottom-left
        return const Offset(-1, 1);
      case 'Imagem': // top-right
        return const Offset(1, -1);
      case 'Voz': // bottom-center
        return const Offset(0, 1);
      case 'URL': // top-left
        return const Offset(-1, -1);
      case 'Contato': // bottom-right
        return const Offset(1, 1);
      default:
        return Offset.zero;
    }
  }
}

class MenuOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool showLabels;
  final VoidCallback onPressed;
  final AnimationController optionController;
  final Animation<double> optionScaleAnimation;
  final Offset Function(String label) getInitialOffset;

  const MenuOption({
    super.key,
    required this.icon,
    required this.label,
    required this.showLabels,
    required this.onPressed,
    required this.optionController,
    required this.optionScaleAnimation,
    required this.getInitialOffset,
  });

  @override
  Widget build(BuildContext context) {
    double tiltAngle = 0;
    switch (label) {
      case 'URL':
        tiltAngle = -8 * (pi / 180);
        break;
      case 'Voz':
        tiltAngle = 6 * (pi / 180);
        break;
      case 'Imagem':
        tiltAngle = -10 * (pi / 180);
        break;
      case 'Nota':
        tiltAngle = 8 * (pi / 180);
        break;
      case 'Contato':
        tiltAngle = -6 * (pi / 180);
        break;
      default:
        break;
    }

    return SlideTransition(
      position: Tween<Offset>(
        begin: getInitialOffset(label),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: optionController,
          curve: Curves.easeInOutBack,
        ),
      ),
      child: ScaleTransition(
        scale: optionScaleAnimation,
        child: Transform.rotate(
          angle: tiltAngle,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.all(0),
            ),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      DecoratedIcon(
                        icon: Icon(
                          icon,
                          fill: 1,
                          size: 50,
                          color: Colors.black87,
                          shadows: const [
                            Shadow(
                              blurRadius: 10,
                              color: Colors.black,
                              offset: Offset(0, 0),
                            )
                          ],
                        ),
                        decoration: const IconDecoration(
                          border: IconBorder(color: Colors.white, width: 5),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black,
                            boxShadow: [
                              BoxShadow(
                                  blurRadius: 0.5,
                                  color: Colors.black,
                                  offset: Offset(0, 0)),
                            ],
                            border: Border(
                              top: BorderSide(color: Colors.white, width: 2.5),
                              left: BorderSide(color: Colors.white, width: 2.5),
                              bottom:
                                  BorderSide(color: Colors.white, width: 2.5),
                              right:
                                  BorderSide(color: Colors.white, width: 2.5),
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.add,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Visibility(
                  visible: showLabels,
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 2,
                      ),
                      Text(
                        label,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

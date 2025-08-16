import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_app/widgets/cards/note.dart';
import 'package:flutter_app/widgets/gradient_text.dart';
import 'package:flutter_app/widgets/popups/popupmenu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _togglePopup() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close Popup',
      transitionBuilder: (context, fadeIn, _, child) {
        return FadeTransition(opacity: fadeIn, child: child);
      },
      pageBuilder: (context, _, __) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: PopupMenu(
                onClose: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final statusBarBrightness = isDarkMode ? Brightness.light : Brightness.dark;

    final notes = [
      Note(title: "Teste", content: "Teste", timeAgo: "1 segundo atrás"),
      Note(title: "Teste 2", content: "Teste 2", timeAgo: "1 minuto atrás"),
      Note(title: "Teste 3", content: "Teste 3", timeAgo: "1 hora atrás"),
      Note(title: "Teste 4", content: "Teste 4", timeAgo: "1 dia atrás"),
      Note(title: "Teste 5", content: "Teste 5", timeAgo: "1 semana atrás"),
      Note(title: "Teste 6", content: "Teste 6", timeAgo: "1 mês atrás"),
      Note(title: "Teste 7", content: "Teste 7", timeAgo: "1 ano atrás"),
      Note(title: "Teste 8", content: "Teste 8", timeAgo: "1 ano atrás"),
    ];

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Theme.of(context).colorScheme.surface,
      statusBarIconBrightness: statusBarBrightness,
      systemNavigationBarColor: Theme.of(context).colorScheme.surface,
      systemNavigationBarIconBrightness: statusBarBrightness,
    ));

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      extendBodyBehindAppBar: true,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: statusBarBrightness,
          systemNavigationBarColor: Theme.of(context).colorScheme.surface,
          systemNavigationBarIconBrightness: statusBarBrightness,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // App Bar
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                          ),
                          onPressed: () {},
                        ),
                        const Expanded(
                          child: GradientText(
                            text: 'Grupo de anotações 1',
                            textStyle: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.tune_rounded,
                            color: Theme.of(context).iconTheme.color,
                          ),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),

                  // Subtitle
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Icon(
                            Icons.note_rounded,
                            size: 16,
                            color: isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${notes.length} notas | Hoje',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDarkMode
                                  ? Colors.grey[300]
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Main Content
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      childAspectRatio: 1,
                      padding: const EdgeInsets.all(16),
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children:
                          notes.map((note) => NoteCard(note: note)).toList(),
                    ),
                  ),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        border: Border.all(
                          color:
                              Theme.of(context).dividerColor.withOpacity(0.3),
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Theme.of(context).shadowColor.withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Icon(
                              Icons.search_rounded,
                              color:
                                  isDarkMode ? Colors.grey[400] : Colors.grey,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Procurar por...',
                                hintStyle: TextStyle(
                                  color: isDarkMode
                                      ? Colors.grey[400]
                                      : Colors.grey,
                                ),
                              ),
                              style: TextStyle(
                                color:
                                    isDarkMode ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.auto_awesome_rounded,
                              color:
                                  isDarkMode ? Colors.grey[400] : Colors.grey,
                            ),
                            onPressed: () {},
                          ),
                          AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              return RotationTransition(
                                turns:
                                    Tween<double>(begin: 0, end: 0.125).animate(
                                  CurvedAnimation(
                                    parent: _animationController,
                                    curve: Curves.easeInOutBack,
                                  ),
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    Icons.add_circle_rounded,
                                    color: isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey,
                                  ),
                                  onPressed: _togglePopup,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

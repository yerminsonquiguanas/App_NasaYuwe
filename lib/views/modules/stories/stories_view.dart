import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/stories_controller.dart';
import '../../../models/stories_model.dart';
import '../../widgets/widgets_toys.dart';

class StoriesView extends StatelessWidget {
  const StoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<StoriesController>();

    return Scaffold(
      backgroundColor: const Color(0xFF1A2B4C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/background/background_stories.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0F172A), Color(0xFF1A2B4C)],
                ),
              ),
            ),
          ),
          // Capa oscura para que resalten las tarjetas
          Container(color: Colors.black.withValues(alpha: 0.4)),
          
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: c.isInList
                  ? _StoriesList(c: c, key: const ValueKey('list'))
                  : _StoryDetail(c: c, key: const ValueKey('detail')),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 1. VISTA DE LA LISTA DE CUENTOS
// ==========================================
class _StoriesList extends StatelessWidget {
  const _StoriesList({required this.c, super.key});

  final StoriesController c;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          // BARRA SUPERIOR CON EL TÍTULO INTEGRADO
          _TopBar(
            title: 'Cuentos',
            onBack: () => c.back(context),
            onHome: () => c.goHome(context),
            onClose: () => c.closeApp(),
          ),
          
          const SizedBox(height: 20),
          
          // Lista de cuentos
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 20, top: 10),
              itemCount: c.model.stories.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final story = c.model.stories[index];
                return _StoryCard(
                  story: story,
                  index: index,
                  onTap: () => c.openStory(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de cuento rediseñada estilo "Libro"
class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.story,
    required this.index,
    required this.onTap,
  });

  final Story story;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(story.colorHex);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 100)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Presionable(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBF1D8), // Fondo color pergamino
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Lomo del libro (Acento de color a la izquierda)
                  Container(
                    width: 10,
                    color: color,
                  ),
                  // Icono del libro
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.menu_book_rounded, color: color, size: 28),
                    ),
                  ),
                  // Título
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          story.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF3E2723), // Café oscuro
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Flecha
                  Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Icon(Icons.arrow_forward_ios_rounded, color: color, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. VISTA DE DETALLE DEL CUENTO
// ==========================================
class _StoryDetail extends StatelessWidget {
  const _StoryDetail({required this.c, super.key});

  final StoriesController c;

  @override
  Widget build(BuildContext context) {
    final story = c.currentStory;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          _TopBar(
            title: story.title,
            onBack: () => c.back(context),
            onHome: () => c.goHome(context),
            onClose: () => c.closeApp(),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white24, width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TabButton(
                          title: 'Español',
                          icon: '🇪🇸',
                          isActive: c.isSpanish,
                          onTap: () => c.setTab(true),
                        ),
                      ),
                      Expanded(
                        child: _TabButton(
                          title: 'Nasa Yuwe',
                          icon: '🌿',
                          isActive: !c.isSpanish,
                          onTap: () => c.setTab(false),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Presionable(
                onTap: c.playAudio,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Color(story.colorHex),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                  child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 26),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.05),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Container(
                key: ValueKey(c.isSpanish),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: c.isSpanish ? Colors.white : const Color(0xFFFBF1D8),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Text(
                    c.isSpanish ? story.spanishText : story.nasaText,
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.6,
                      color: c.isSpanish ? Colors.black87 : const Color(0xFF3E2723),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String title;
  final String icon;
  final bool isActive;
  final VoidCallback onTap;

  const _TabButton({
    required this.title,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isActive ? Colors.black87 : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3. BARRA SUPERIOR COMPARTIDA
// ==========================================
class _TopBar extends StatelessWidget {
  final String? title;
  final VoidCallback onBack;
  final VoidCallback onHome;
  final VoidCallback onClose;

  const _TopBar({
    this.title,
    required this.onBack,
    required this.onHome,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Row(
        children: [
          _CircleBtn(icon: Icons.arrow_back_rounded, color: const Color(0xFF4CB043), onTap: onBack),
          const SizedBox(width: 8),
          _CircleBtn(icon: Icons.home_rounded, color: const Color(0xFFF5922B), onTap: onHome),
          
          // El título ahora está aquí, integrado en la barra
          if (title != null)
            Expanded(
              child: Center(
                child: Text(
                  title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFFF1CC),
                    letterSpacing: 1.2,
                    shadows: [
                      Shadow(color: Colors.black87, blurRadius: 5, offset: Offset(2, 2)),
                    ],
                  ),
                ),
              ),
            )
          else
            const Spacer(),
            
          _CircleBtn(icon: Icons.close_rounded, color: const Color(0xFFE5484D), onTap: onClose),
        ],
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
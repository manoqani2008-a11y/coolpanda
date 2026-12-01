import 'package:flutter/material.dart';

import '../theme.dart';
import 'listen_screen.dart';
import 'quran_list_screen.dart';
import 'reader_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';
import 'translation_screen.dart';

class _Dest {
  final String label;
  final IconData icon;
  const _Dest(this.label, this.icon);
}

const _dests = [
  _Dest('Bosh sahifa', Icons.home_outlined),
  _Dest("Qur'on", Icons.menu_book_outlined),
  _Dest('Tarjima', Icons.translate),
  _Dest('Tinglash', Icons.headphones_outlined),
  _Dest('Saqlangan', Icons.bookmark_border),
  _Dest('Sozlamalar', Icons.tune),
];

/// Asosiy qobiq: keng ekranda chap tomonda suzuvchi menyu (planshet/iPad),
/// telefonda pastki menyu.
class Shell extends StatefulWidget {
  const Shell({super.key});

  /// Istalgan ekrandan bo'limni almashtirish (masalan, suradan o'qishga o'tish).
  static void go(BuildContext context, int index) =>
      context.findAncestorStateOfType<_ShellState>()?.go(index);

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  void go(int i) => setState(() => _i = i);

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final pages = [
      ReaderScreen(active: _i == 0),
      const QuranListScreen(),
      const TranslationScreen(),
      ListenScreen(active: _i == 3),
      const SavedScreen(),
      const SettingsScreen(),
    ];
    final body = IndexedStack(index: _i, children: pages);

    if (wide) {
      return Scaffold(
        body: NightBackground(
          child: Stack(
            children: [
              Positioned.fill(child: body),
              Positioned(
                left: 16,
                top: 0,
                bottom: 0,
                child: Center(child: _Rail(index: _i, onTap: go)),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: NightBackground(child: body),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: p.bg.withValues(alpha: .96),
          indicatorColor: p.blue.withValues(alpha: .18),
          labelTextStyle: WidgetStatePropertyAll(AppText.ui(11, color: p.dim)),
          iconTheme: WidgetStateProperty.resolveWith(
            (s) => IconThemeData(color: s.contains(WidgetState.selected) ? p.blue : p.dim),
          ),
        ),
        child: NavigationBar(
          height: 66,
          selectedIndex: _i,
          onDestinationSelected: go,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          destinations: [
            for (final d in _dests) NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _Rail({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: p.card.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _dests.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Tooltip(
                message: _dests[i].label,
                child: IconButton(
                  onPressed: () => onTap(i),
                  icon: Icon(_dests[i].icon),
                  color: i == index ? p.blue : p.dim,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: i == index ? p.blue.withValues(alpha: .16) : null,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

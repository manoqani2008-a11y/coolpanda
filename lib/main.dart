import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

void main() => runApp(const ManoApp());

class ManoApp extends StatelessWidget {
  const ManoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: "Ma'no",
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeScreen(),
      );
}

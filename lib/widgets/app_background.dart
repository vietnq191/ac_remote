import 'package:flutter/material.dart';

/* Dark diagonal gradient background shared by every screen. */
class AppBackground extends StatelessWidget {
  const AppBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A) /* Slate 900 */,
            Color(0xFF020617) /* Slate 950 */,
            Color(0xFF1E1E38) /* dark purple-blue */,
          ],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../services/language_service.dart';

/* "My devices" title + subtitle + settings button. */
class HomeHeader extends StatelessWidget {
  final VoidCallback onOpenSettings;

  const HomeHeader({super.key, required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.translate('my_devices'),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              lang.translate('choose_ac'),
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(
            Icons.settings_rounded,
            color: Colors.white70,
            size: 28,
          ),
          onPressed: onOpenSettings,
          tooltip: lang.translate('settings'),
        ),
      ],
    );
  }
}

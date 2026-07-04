import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../services/language_service.dart';

Future<void> showSettingsDialog(
  BuildContext context, {
  required VoidCallback onLanguageChanged,
}) {
  final lang = LanguageService();
  return showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AlertDialog(
              backgroundColor: const Color(0xFF1E293B).withOpacity(0.8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                  width: 1.5,
                ),
              ),
              title: Text(
                lang.translate('settings'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        lang.translate('language'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      DropdownButton<String>(
                        value: lang.currentLanguage,
                        dropdownColor: const Color(0xFF1E293B),
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(
                            value: 'vi',
                            child: Text(
                              'Tiếng Việt',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(
                              'English',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              lang.setLanguage(value);
                            });
                            onLanguageChanged();
                          }
                        },
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white12, height: 24),
                  Text(
                    lang.translate('author'),
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Yuè',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'vietnq191@gmail.com',
                    style: TextStyle(color: Colors.grey[300], fontSize: 14),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    lang.translate('close'),
                    style: const TextStyle(color: Colors.blueAccent),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

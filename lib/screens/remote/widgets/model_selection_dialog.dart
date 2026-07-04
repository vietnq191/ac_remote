import 'package:flutter/material.dart';
import '../../../services/language_service.dart';

Future<void> showModelSelectionDialog(
  BuildContext context, {
  required List<String> models,
  required String selectedModel,
  required ValueChanged<String> onSelect,
}) {
  final lang = LanguageService();
  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          lang.translate('model'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: models.map((model) {
            final isSelected = model == selectedModel;
            return ListTile(
              title: Text(
                model,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF00D2FF) : Colors.white70,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check_circle_rounded, color: Color(0xFF00D2FF))
                  : null,
              onTap: () {
                Navigator.pop(context);
                onSelect(model);
              },
            );
          }).toList(),
        ),
      );
    },
  );
}

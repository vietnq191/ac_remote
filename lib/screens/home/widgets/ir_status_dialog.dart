import 'package:flutter/material.dart';
import '../../../services/language_service.dart';

Future<void> showIrStatusDialog(BuildContext context, {required bool isWarning}) {
  final lang = LanguageService();
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.5),
        ),
        title: Row(
          children: [
            Icon(
              isWarning ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
              color: isWarning ? Colors.redAccent : Colors.greenAccent,
              size: 28,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isWarning
                    ? lang.translate('ir_warning_title')
                    : lang.translate('ir_success_title'),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          isWarning ? lang.translate('no_ir_hardware') : lang.translate('ir_success_message'),
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              lang.translate('close'),
              style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      );
    },
  );
}

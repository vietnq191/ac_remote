import 'package:flutter/material.dart';
import '../../../models/ac_brand.dart';
import '../../../services/language_service.dart';

Future<void> showDeleteDeviceDialog(
  BuildContext context, {
  required AcBrand brand,
  required VoidCallback onConfirm,
}) {
  final lang = LanguageService();
  final isEnglish = lang.currentLanguage != 'vi';
  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isEnglish ? 'Delete Device' : 'Xoá thiết bị',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          isEnglish
              ? 'Are you sure you want to delete this device?'
              : 'Bạn có chắc muốn xoá thiết bị này?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              isEnglish ? 'Cancel' : 'Huỷ',
              style: const TextStyle(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: Text(
              isEnglish ? 'Delete' : 'Xoá',
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      );
    },
  );
}

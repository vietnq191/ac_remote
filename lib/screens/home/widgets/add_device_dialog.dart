import 'package:flutter/material.dart';
import '../../../models/ac_brand.dart';
import '../../../services/language_service.dart';

Future<void> showAddDeviceDialog(
  BuildContext context, {
  required ValueChanged<AcBrand> onAdd,
}) {
  final lang = LanguageService();
  final isVi = lang.currentLanguage == 'vi';
  AcBrand selectedBrand = AcBrand.lg;

  return showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.5),
            ),
            title: Text(
              isVi ? 'Thêm máy lạnh mới' : 'Add New AC',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isVi ? 'Chọn thương hiệu:' : 'Select Brand:',
                  style: TextStyle(color: Colors.grey[400], fontSize: 14),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<AcBrand>(
                      value: selectedBrand,
                      dropdownColor: const Color(0xFF0F172A),
                      isExpanded: true,
                      items: AcBrand.values
                          .map(
                            (brand) => DropdownMenuItem(
                              value: brand,
                              child: Text(
                                brand.displayName,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedBrand = value;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  lang.translate('close'),
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              TextButton(
                onPressed: () {
                  onAdd(selectedBrand);
                  Navigator.pop(context);
                },
                child: Text(
                  isVi ? 'Thêm' : 'Add',
                  style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

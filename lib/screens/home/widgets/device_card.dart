import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../models/ac_brand.dart';
import '../../../services/language_service.dart';
import 'brand_logo.dart';
import 'delete_device_dialog.dart';

class DeviceCard extends StatelessWidget {
  final AcBrand brand;
  final bool isDefault;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const DeviceCard({
    super.key,
    required this.brand,
    required this.isDefault,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDefault
              ? Colors.blue.withOpacity(0.4)
              : Colors.white.withOpacity(0.08),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: isDefault
                ? Colors.blue.withOpacity(0.05)
                : Colors.white.withOpacity(0.02),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              leading: BrandLogo(brand: brand, isDefault: isDefault),
              title: Text(
                brand.displayName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isDefault) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        lang.translate('default_badge'),
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.blue[200],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  /* Delete is triggered via onLongPress instead */
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: isDefault ? Colors.blue[200] : Colors.grey[600],
                    size: 16,
                  ),
                ],
              ),
              onTap: onTap,
              onLongPress: () => showDeleteDeviceDialog(
                context,
                brand: brand,
                onConfirm: onDelete,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

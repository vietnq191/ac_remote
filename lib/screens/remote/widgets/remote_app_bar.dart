import 'package:flutter/material.dart';
import 'model_selection_dialog.dart';

/* Back button, brand name + model selector, and default-device star. */
class RemoteAppBar extends StatelessWidget {
  final String brandName;
  final Color themeColor;
  final List<String> supportedModels;
  final String selectedModel;
  final bool isDefault;
  final ValueChanged<String> onSelectModel;
  final VoidCallback onToggleDefault;

  const RemoteAppBar({
    super.key,
    required this.brandName,
    required this.themeColor,
    required this.supportedModels,
    required this.selectedModel,
    required this.isDefault,
    required this.onSelectModel,
    required this.onToggleDefault,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.maybePop(context),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                brandName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              if (supportedModels.length > 1)
                GestureDetector(
                  onTap: () => showModelSelectionDialog(
                    context,
                    models: supportedModels,
                    selectedModel: selectedModel,
                    onSelect: onSelectModel,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          selectedModel,
                          style: TextStyle(
                            fontSize: 11,
                            color: themeColor.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 13,
                          color: themeColor.withOpacity(0.9),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: Icon(
              isDefault ? Icons.star_rounded : Icons.star_border_rounded,
              color: isDefault ? const Color(0xFFFFD700) : Colors.white60,
              size: 28,
            ),
            onPressed: onToggleDefault,
            tooltip: 'Đặt làm thiết bị mặc định khi mở app',
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_theme.dart';
import 'theme_controller.dart';

/// Opens a small sheet with the three theme choices. Pass [onBrand] when the
/// button sits on a coloured header so it stays readable.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key, this.onBrand = false, this.color});

  final bool onBrand;

  /// Explicit icon colour, e.g. paper on the login hero in both themes.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final controller = Get.find<ThemeController>();
    final icon = switch (controller.mode.value) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };

    return IconButton(
      tooltip: 'Tema',
      onPressed: () => _showPicker(context, controller),
      icon: Icon(icon, color: color ?? (onBrand ? colors.onBrand : colors.ink)),
    );
  }

  void _showPicker(BuildContext context, ThemeController controller) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final colors = sheetContext.colors;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tema aplikasi', style: sheetContext.display(20)),
                const SizedBox(height: 4),
                Text(
                  'Pilih tampilan terang, gelap, atau ikuti tema HP.',
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Column(
                    children: [
                      _option(
                        sheetContext,
                        controller,
                        ThemeMode.system,
                        Icons.brightness_auto_outlined,
                        'Ikuti tema HP',
                      ),
                      _option(
                        sheetContext,
                        controller,
                        ThemeMode.light,
                        Icons.light_mode_outlined,
                        'Terang',
                      ),
                      _option(
                        sheetContext,
                        controller,
                        ThemeMode.dark,
                        Icons.dark_mode_outlined,
                        'Gelap',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _option(
    BuildContext context,
    ThemeController controller,
    ThemeMode mode,
    IconData icon,
    String label,
  ) {
    final colors = context.colors;
    final selected = controller.mode.value == mode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          controller.setMode(mode);
          Navigator.of(context).pop();
        },
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? colors.brandSoft : colors.surface,
            border: Border.all(color: selected ? colors.brand : colors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? colors.brand : colors.muted,
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: colors.ink,
                ),
              ),
              const Spacer(),
              if (selected)
                Icon(Icons.check_rounded, size: 20, color: colors.brand),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Shared three-item bottom navigation used by the customer screens.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.activeIndex,
    required this.onTap,
  });

  final int activeIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (icon: Icons.home_outlined, label: 'Beranda'),
    (icon: Icons.confirmation_number_outlined, label: 'Tiket Saya'),
    (icon: Icons.logout_rounded, label: 'Keluar'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.navSurface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: appMotion(
                            context,
                            const Duration(milliseconds: 160),
                          ),
                          width: i == activeIndex ? 60 : 0,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colors.brand,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Icon(
                          _items[i].icon,
                          size: 25,
                          color: i == activeIndex ? colors.brand : colors.muted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].label,
                          textAlign: TextAlign.center,
                          style: context.sans(
                            13,
                            weight: i == activeIndex
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: i == activeIndex
                                ? colors.brand
                                : colors.muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

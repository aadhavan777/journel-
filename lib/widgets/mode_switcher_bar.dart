import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/constants.dart';
import '../providers/ui_mode_provider.dart';

class ModeSwitcherBar extends ConsumerWidget {
  const ModeSwitcherBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMode = ref.watch(uiModeProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF181B24) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _buildItem(
            context: context,
            ref: ref,
            mode: AppUiMode.focus,
            label: 'Focus',
            icon: Icons.edit_note_rounded,
            isSelected: currentMode == AppUiMode.focus,
          ),
          _buildItem(
            context: context,
            ref: ref,
            mode: AppUiMode.timeline,
            label: 'Timeline',
            icon: Icons.timeline_rounded,
            isSelected: currentMode == AppUiMode.timeline,
          ),
          _buildItem(
            context: context,
            ref: ref,
            mode: AppUiMode.insights,
            label: 'Insights',
            icon: Icons.insights_rounded,
            isSelected: currentMode == AppUiMode.insights,
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required BuildContext context,
    required WidgetRef ref,
    required AppUiMode mode,
    required String label,
    required IconData icon,
    required bool isSelected,
  }) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(uiModeProvider.notifier).setMode(mode);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected ? primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primary.withAlpha(80),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? Colors.white
                    : (Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B)),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : (Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

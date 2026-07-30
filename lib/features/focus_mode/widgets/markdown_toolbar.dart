import 'package:flutter/material.dart';

class MarkdownToolbar extends StatelessWidget {
  final TextEditingController controller;

  const MarkdownToolbar({super.key, required this.controller});

  void _insertFormatting(String prefix, [String suffix = '']) {
    final selection = controller.selection;
    final text = controller.text;

    if (selection.start >= 0 && selection.end >= 0) {
      final selectedText = text.substring(selection.start, selection.end);
      final newText = text.replaceRange(
        selection.start,
        selection.end,
        '$prefix$selectedText$suffix',
      );
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: selection.start + prefix.length + selectedText.length + suffix.length,
        ),
      );
    } else {
      controller.text += '$prefix$suffix';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2230) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _btn(Icons.format_bold_rounded, () => _insertFormatting('**', '**')),
            _btn(Icons.format_italic_rounded, () => _insertFormatting('*', '*')),
            _btn(Icons.title_rounded, () => _insertFormatting('# ')),
            _btn(Icons.format_quote_rounded, () => _insertFormatting('> ')),
            _btn(Icons.format_list_bulleted_rounded, () => _insertFormatting('- ')),
            _btn(Icons.check_box_outlined, () => _insertFormatting('- [ ] ')),
            _btn(Icons.code_rounded, () => _insertFormatting('`', '`')),
          ],
        ),
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, size: 20),
      onPressed: onTap,
      splashRadius: 20,
    );
  }
}

import 'package:flutter/material.dart';
import '../core/utils/app_theme.dart';

class SearchField extends StatefulWidget {
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;

  const SearchField({super.key, required this.onSearch, required this.onClear});

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final has = _ctrl.text.isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppTheme.surfaceHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.cardBorder, width: 0.5),
      ),
      child: TextField(
        controller: _ctrl,
        onSubmitted: (v) {
          if (v.trim().isNotEmpty) widget.onSearch(v.trim());
        },
        onChanged: (v) {
          if (v.trim().isEmpty) widget.onClear();
        },
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search for a movie...',
          hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppTheme.textMuted, size: 20),
          suffixIcon: _hasText
              ? GestureDetector(
                  onTap: () {
                    _ctrl.clear();
                    widget.onClear();
                  },
                  child: const Icon(Icons.close_rounded,
                      color: AppTheme.textMuted, size: 18),
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        textInputAction: TextInputAction.search,
      ),
    );
  }
}

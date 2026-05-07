import 'package:flutter/material.dart';
import '../../../core/constants/app_color_scheme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class HomeSearchBar extends StatefulWidget {
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterTap;

  /// When provided the bar becomes a read-only tap target that calls [onTap]
  /// instead of opening the keyboard (used on the home screen to push the
  /// dedicated search screen).
  final VoidCallback? onTap;

  const HomeSearchBar({
    super.key,
    required this.onChanged,
    required this.onFilterTap,
    this.onTap,
  });

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
      widget.onChanged(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNavMode = widget.onTap != null;

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: isNavMode ? widget.onTap : null,
            child: TextField(
              controller: _controller,
              readOnly: isNavMode,
              onTap: isNavMode ? widget.onTap : null,
              style: AppTextStyles.titleMedium,
              decoration: InputDecoration(
                hintText: 'Search places...',
                hintStyle: AppTextStyles.bodyMedium
                    .copyWith(color: context.colors.textHint),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: context.colors.textHint,
                  size: 20,
                ),
                suffixIcon: !isNavMode
                    ? AnimatedOpacity(
                        opacity: _hasText ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: IconButton(
                          icon: Icon(Icons.close_rounded,
                              color: context.colors.textHint, size: 18),
                          onPressed: () {
                            _controller.clear();
                            widget.onChanged('');
                          },
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: widget.onFilterTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: context.colors.searchBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.tune_rounded,
              color: context.colors.textSecondary,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

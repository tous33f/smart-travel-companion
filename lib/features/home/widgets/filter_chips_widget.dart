import 'package:flutter/material.dart';
import '../../../core/constants/app_color_scheme.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../viewmodels/home_viewmodel.dart';

class FilterChipsRow extends StatelessWidget {
  final PlaceFilter activeFilter;
  final ValueChanged<PlaceFilter> onFilterSelected;

  const FilterChipsRow({
    super.key,
    required this.activeFilter,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: PlaceFilter.values.map((filter) {
        final isSelected = filter == activeFilter;
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: _FilterChip(
            label: _labelFor(filter),
            isSelected: isSelected,
            onTap: () => onFilterSelected(filter),
          ),
        );
      }).toList(),
    );
  }

  String _labelFor(PlaceFilter filter) {
    switch (filter) {
      case PlaceFilter.all:
        return 'All';
      case PlaceFilter.favorites:
        return 'Favorites';
      case PlaceFilter.recent:
        return 'Recent';
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : context.colors.chipUnselectedBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: isSelected
              ? AppTextStyles.chipSelected
              : AppTextStyles.chipUnselected.copyWith(
                  color: context.colors.chipUnselectedText,
                ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/enums/expense_category.dart';

class CategoryIconLabel extends StatelessWidget {
  final ExpenseCategory category;
  final double iconSize;
  final bool showLabel;
  final bool compact;

  const CategoryIconLabel({
    super.key,
    required this.category,
    this.iconSize = 22,
    this.showLabel = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width:  compact ? 32 : 40,
          height: compact ? 32 : 40,
          decoration: BoxDecoration(
            color:        color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(compact ? 8 : 12),
          ),
          child: Icon(category.icon, color: color, size: iconSize),
        ),
        if (showLabel) ...[
          const SizedBox(width: 10),
          Text(
            category.label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ],
    );
  }
}

/// Standalone circular badge used in chips and selectors.
class CategoryBadge extends StatelessWidget {
  final ExpenseCategory category;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryBadge({
    super.key,
    required this.category,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: 16,
              color: selected ? Colors.white : color,
            ),
            const SizedBox(width: 6),
            Text(
              category.label,
              style: TextStyle(
                color:      selected ? Colors.white : color,
                fontWeight: FontWeight.w600,
                fontSize:   13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../theme/app_colors.dart';

IconData categoryIcon(QuestionCategory category) {
  return switch (category) {
    QuestionCategory.rambu => Icons.signpost_rounded,
    QuestionCategory.etika => Icons.volunteer_activism_rounded,
    QuestionCategory.prioritas => Icons.emergency_rounded,
  };
}

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    this.withIcon = false,
  });

  final QuestionCategory category;
  final bool withIcon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.categoryColor(category);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: 'Kategori ${category.label}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (withIcon)
            Icon(categoryIcon(category), size: 16, color: color)
          else
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          const SizedBox(width: 6),
          Text(
            category.label,
            style: textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

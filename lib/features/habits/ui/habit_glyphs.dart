import '../../../shared/widgets/pixel_art.dart';
import '../domain/habit_framework.dart';

/// The pixel icon of each habit category, drawn in its colour
/// (`category.colorIn(context.tokens)`).
extension HabitCategoryGlyph on HabitCategory {
  PixelGlyph get glyph => switch (this) {
    HabitCategory.fitness => PixelGlyph.bolt,
    HabitCategory.learning => PixelGlyph.book,
    HabitCategory.mindfulness => PixelGlyph.leaf,
    HabitCategory.organization => PixelGlyph.list,
  };
}

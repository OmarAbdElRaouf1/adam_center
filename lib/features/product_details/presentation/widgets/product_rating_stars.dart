import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/theme/store_theme.dart';

/// Star yellow, kept the same in light and dark so ratings read instantly.
const productStarColor = Color(0xFFE0A526);

/// Read-only row of stars; fractional ratings fill partially.
class ProductRatingStars extends StatelessWidget {
  const ProductRatingStars({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return RatingBarIndicator(
      rating: rating,
      itemCount: 5,
      itemSize: size.sp,
      unratedColor: context.palette.border,
      itemBuilder: (_, _) =>
          const Icon(Icons.star_rounded, color: productStarColor),
    );
  }
}

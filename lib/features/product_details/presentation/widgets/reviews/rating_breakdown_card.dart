import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/product_details/data/models/product_reviews_model.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_rating_stars.dart';

/// Big average on one side, a bar per star (5 → 1) on the other.
class RatingBreakdownCard extends StatelessWidget {
  const RatingBreakdownCard({super.key, required this.reviews});

  final ProductReviewsModel reviews;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                context.localizeDigits(reviews.average.toStringAsFixed(1)),
                style: TextStyle(
                  fontSize: 38.sp,
                  fontWeight: FontWeight.w800,
                  color: palette.ink,
                ),
              ),
              ProductRatingStars(rating: reviews.average, size: 15),
              Gap(6.h),
              Text(
                '{} ratings'.tr(
                  args: [context.localizeDigits('${reviews.total}')],
                ),
                style: TextStyle(fontSize: 12.5.sp, color: palette.muted),
              ),
            ],
          ),
          Gap(20.w),
          Expanded(
            child: Column(
              children: [
                for (var star = 5; star >= 1; star--)
                  _StarBar(
                    star: star,
                    count: reviews.starCounts[star - 1],
                    total: reviews.total,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StarBar extends StatelessWidget {
  const _StarBar({
    required this.star,
    required this.count,
    required this.total,
  });

  final int star;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = TextStyle(fontSize: 12.sp, color: palette.muted);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Text(context.localizeDigits('$star'), style: style),
          Gap(3.w),
          Icon(Icons.star_rounded, size: 13.sp, color: productStarColor),
          Gap(8.w),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : count / total,
                minHeight: 7.h,
                backgroundColor: palette.surfaceAlt,
                color: productStarColor,
              ),
            ),
          ),
          SizedBox(
            width: 28.w,
            child: Text(
              context.localizeDigits('$count'),
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/product_details/data/models/product_reviews_model.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_rating_stars.dart';

/// One customer's review: avatar initial, name, stars, date and comment.
class ReviewCommentTile extends StatelessWidget {
  const ReviewCommentTile({super.key, required this.review});

  final ProductCommentModel review;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = review.name.isEmpty ? 'Customer'.tr() : review.name;
    final date = review.date.split('T').first;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17.r,
                backgroundColor: palette.goldSoft,
                child: Text(
                  name.characters.first,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: palette.gold,
                  ),
                ),
              ),
              Gap(10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    if (review.rating > 0)
                      ProductRatingStars(
                        rating: review.rating.toDouble(),
                        size: 13,
                      ),
                  ],
                ),
              ),
              if (date.isNotEmpty)
                Text(
                  context.localizeDigits(date),
                  style: TextStyle(fontSize: 11.5.sp, color: palette.subtle),
                ),
            ],
          ),
          if (review.comment.trim().isNotEmpty) ...[
            Gap(10.h),
            Text(
              review.comment,
              style: TextStyle(
                fontSize: 14.sp,
                height: 1.55,
                color: palette.ink.withValues(alpha: 0.85),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

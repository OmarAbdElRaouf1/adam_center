import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/product_details/data/models/product_reviews_model.dart';
import 'package:the_one_test/features/product_details/presentation/manager/product_reviews_cubit/product_reviews_cubit.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_rating_stars.dart';

/// Stars, average and rating count under the product name — hidden until
/// the product has at least one rating.
class ProductRatingSummary extends StatelessWidget {
  const ProductRatingSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductReviewsCubit, BaseState<ProductReviewsModel>>(
      builder: (context, state) {
        final reviews = state.data;
        if (reviews == null || reviews.total == 0) {
          return const SizedBox.shrink();
        }
        final palette = context.palette;
        return Padding(
          padding: EdgeInsets.only(top: 10.h),
          child: Row(
            children: [
              ProductRatingStars(rating: reviews.average, size: 18),
              Gap(8.w),
              Text(
                context.localizeDigits(reviews.average.toStringAsFixed(1)),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: palette.ink,
                ),
              ),
              Gap(6.w),
              Text(
                '(${'{} ratings'.tr(args: [context.localizeDigits('${reviews.total}')])})',
                style: TextStyle(fontSize: 13.sp, color: palette.muted),
              ),
            ],
          ),
        );
      },
    );
  }
}

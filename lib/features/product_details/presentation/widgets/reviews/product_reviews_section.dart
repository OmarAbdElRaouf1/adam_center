import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';
import 'package:the_one_test/features/product_details/data/models/product_reviews_model.dart';
import 'package:the_one_test/features/product_details/presentation/manager/product_reviews_cubit/product_reviews_cubit.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/reviews/rating_breakdown_card.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/reviews/review_comment_tile.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/reviews/write_review_sheet.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/skeletons/reviews_skeleton.dart';

/// "Ratings & reviews": the star breakdown, the latest comments (all of
/// them on demand) and a button to write one.
class ProductReviewsSection extends StatefulWidget {
  const ProductReviewsSection({super.key});

  @override
  State<ProductReviewsSection> createState() => _ProductReviewsSectionState();
}

class _ProductReviewsSectionState extends State<ProductReviewsSection> {
  static const _collapsedCount = 3;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductReviewsCubit, BaseState<ProductReviewsModel>>(
      builder: (context, state) {
        // Reviews are extra info: a failed load just hides the section.
        if (state.isFailure) return const SizedBox.shrink();
        final reviews = state.data ?? const ProductReviewsModel();
        final comments = reviews.comments;
        final visible = _showAll
            ? comments
            : comments.take(_collapsedCount).toList();

        return Padding(
          padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StoreSectionLabel('Ratings & Reviews'.tr()),
              Gap(14.h),
              if (state.isLoading && state.data == null)
                const ReviewsSkeleton()
              else if (reviews.isEmpty)
                _NoReviews()
              else ...[
                RatingBreakdownCard(reviews: reviews),
                for (final review in visible) ...[
                  Gap(10.h),
                  ReviewCommentTile(review: review),
                ],
                if (comments.length > _collapsedCount)
                  TextButton(
                    onPressed: () => setState(() => _showAll = !_showAll),
                    child: Text(
                      _showAll
                          ? 'View Less'.tr()
                          : 'Show all reviews ({})'.tr(
                              args: [
                                context.localizeDigits('${comments.length}'),
                              ],
                            ),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: context.palette.gold,
                      ),
                    ),
                  ),
              ],
              Gap(14.h),
              StoreButton(
                label: 'Write a review'.tr(),
                icon: Icons.rate_review_outlined,
                outlined: true,
                height: 50,
                onPressed: () => showWriteReviewSheet(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NoReviews extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Icon(Icons.star_outline_rounded, size: 40.sp, color: palette.subtle),
        Gap(6.h),
        Text(
          'No ratings yet'.tr(),
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
        Text(
          'Be the first to rate this product'.tr(),
          style: TextStyle(fontSize: 13.sp, color: palette.muted),
        ),
      ],
    );
  }
}

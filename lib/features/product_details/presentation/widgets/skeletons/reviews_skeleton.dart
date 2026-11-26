import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/skeletons/product_shimmer.dart';

/// Placeholder shaped like the reviews section: the rating breakdown card
/// (big average + five bars) followed by two comment tiles.
class ReviewsSkeleton extends StatelessWidget {
  const ReviewsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ProductShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Card(
            child: Row(
              children: [
                Column(
                  children: [
                    ShimmerBox(width: 56.w, height: 38, radius: 10),
                    Gap(8.h),
                    ShimmerBox(width: 82.w, height: 12),
                    Gap(8.h),
                    ShimmerBox(width: 60.w, height: 10),
                  ],
                ),
                Gap(20.w),
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < 5; i++)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.h),
                          child: const ShimmerBox(height: 8, radius: 4),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < 2; i++) ...[
            Gap(10.h),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const ShimmerBox(height: 34, circle: true),
                      Gap(10.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerBox(width: 110.w, height: 12),
                          Gap(6.h),
                          ShimmerBox(width: 70.w, height: 10),
                        ],
                      ),
                    ],
                  ),
                  Gap(12.h),
                  const ShimmerBox(height: 10),
                  Gap(6.h),
                  ShimmerBox(width: 180.w, height: 10),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Card outline matching the real tiles; the shimmer fills its contents.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: Colors.white, width: 1.2),
      ),
      child: child,
    );
  }
}

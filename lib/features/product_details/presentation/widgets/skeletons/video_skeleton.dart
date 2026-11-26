import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/skeletons/product_shimmer.dart';

/// Shown over the dark video background while the video loads: a shimmering
/// play button and a progress-bar strip, so the page reads as "video".
class VideoSkeleton extends StatelessWidget {
  const VideoSkeleton({super.key, this.showProgressBar = true});

  final bool showProgressBar;

  @override
  Widget build(BuildContext context) {
    return ProductShimmer.onDark(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ShimmerBox(height: 72, circle: true),
          if (showProgressBar) ...[
            Gap(28.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 48.w),
              child: const ShimmerBox(height: 6, radius: 3),
            ),
            Gap(10.h),
            ShimmerBox(width: 90.w, height: 10),
          ],
        ],
      ),
    );
  }
}

import 'package:shimmer/shimmer.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// One shimmer sweep over a whole skeleton layout, tinted with the store
/// palette so it matches the page (the core grey shimmer doesn't).
/// [ProductShimmer.onDark] is for skeletons drawn over the video's dark
/// background.
class ProductShimmer extends StatelessWidget {
  const ProductShimmer({super.key, required this.child}) : onDark = false;

  const ProductShimmer.onDark({super.key, required this.child}) : onDark = true;

  final Widget child;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Shimmer.fromColors(
      period: const Duration(milliseconds: 1400),
      baseColor: onDark
          ? Colors.white.withValues(alpha: 0.10)
          : palette.surfaceAlt,
      highlightColor: onDark
          ? Colors.white.withValues(alpha: 0.28)
          : palette.surface,
      child: child,
    );
  }
}

/// A solid block inside a [ProductShimmer]; the shimmer paints over it.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height = 12,
    this.radius = 8,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height.w : width,
      height: circle ? height.w : height.h,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius.r),
      ),
    );
  }
}

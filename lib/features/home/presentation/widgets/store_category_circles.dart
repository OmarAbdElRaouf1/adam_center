import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/shimmer_skeletons.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_network_image.dart';

class StoreCircleItemData {
  const StoreCircleItemData({required this.title, required this.image});

  final String title;
  final String image;
}

/// Horizontal row of rounded category thumbnails with their names under
/// them; the selected one gets a gold ring and lifts slightly.
class StoreCategoryCircles extends StatelessWidget {
  const StoreCategoryCircles({
    super.key,
    required this.items,
    required this.onTap,
    this.selectedIndex,
    this.isLoading = false,
  });

  final List<StoreCircleItemData> items;
  final ValueChanged<int> onTap;
  final int? selectedIndex;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final size = (context.screenWidth * 0.2).clamp(72.0, 120.0);

    return SizedBox(
      height: size + 46.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
        physics: isLoading
            ? const NeverScrollableScrollPhysics()
            : const BouncingScrollPhysics(),
        itemCount: isLoading ? 5 : items.length,
        separatorBuilder: (_, _) => Gap(14.w),
        itemBuilder: (context, index) {
          if (isLoading) {
            return Align(
              alignment: Alignment.topCenter,
              child: BlockShimmer(
                width: size,
                height: size,
                borderRadius: BorderRadius.circular(size * 0.32),
              ),
            );
          }
          return Reveal(
            index: index,
            axis: Axis.horizontal,
            child: StoreCategoryCircle(
              data: items[index],
              size: size,
              isSelected: index == selectedIndex,
              onTap: () => onTap(index),
            ),
          );
        },
      ),
    );
  }
}

class StoreCategoryCircle extends StatelessWidget {
  const StoreCategoryCircle({
    super.key,
    required this.data,
    required this.size,
    this.isSelected = false,
    this.onTap,
    this.labelFontSize = 13,
    this.withRing = true,
  });

  final StoreCircleItemData data;
  final double size;
  final bool isSelected;
  final VoidCallback? onTap;
  final double labelFontSize;

  /// Reserves the selection ring around the photo.
  final bool withRing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = size * 0.32;

    return Pressable(
      onTap: onTap,
      scale: 0.92,
      child: SizedBox(
        width: size,
        child: Column(
          children: [
            AnimatedContainer(
              duration: StoreMotion.medium,
              curve: StoreMotion.curve,
              width: size,
              height: size,
              padding: EdgeInsets.all(withRing ? 3.w : 0),
              transform: Matrix4.translationValues(0, isSelected ? -3 : 0, 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: isSelected && withRing ? palette.goldGradient : null,
                color: isSelected && withRing ? null : palette.surface,
                border: withRing && !isSelected
                    ? Border.all(color: palette.border)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? palette.gold.withValues(alpha: 0.35)
                        : palette.shadow,
                    blurRadius: isSelected ? 18.r : 12.r,
                    offset: Offset(0, 6.h),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  withRing ? radius - 3.w : radius,
                ),
                child: StoreNetworkImage(
                  url: data.image,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
            Gap(9.h),
            AnimatedDefaultTextStyle(
              duration: StoreMotion.fast,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: labelFontSize.sp,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? palette.gold : palette.ink,
                height: 1.2,
              ),
              child: Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

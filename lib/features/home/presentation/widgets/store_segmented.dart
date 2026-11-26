import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Segmented control with a gold thumb that slides to the selected option.
/// Each segment is (value, label, optional icon).
class StoreSegmented<T> extends StatelessWidget {
  const StoreSegmented({
    super.key,
    required this.value,
    required this.segments,
    required this.onChanged,
    this.expand = false,
    this.height = 38,
  });

  final T value;
  final List<(T, String, IconData?)> segments;
  final ValueChanged<T> onChanged;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final index = segments.indexWhere((s) => s.$1 == value).clamp(0, 99);
    final count = segments.length;

    Widget track(double segmentWidth) => Container(
      height: height.h,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: StoreMotion.medium,
            curve: StoreMotion.curve,
            alignment: AlignmentDirectional(
              count == 1 ? 0 : -1 + 2 * index / (count - 1),
              0,
            ),
            child: Container(
              width: segmentWidth,
              decoration: BoxDecoration(
                gradient: palette.goldGradient,
                borderRadius: BorderRadius.circular(11.r),
                boxShadow: [
                  BoxShadow(
                    color: palette.gold.withValues(alpha: 0.3),
                    blurRadius: 8.r,
                    offset: Offset(0, 3.h),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < count; i++)
                SizedBox(
                  width: segmentWidth,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(segments[i].$1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (segments[i].$3 != null) ...[
                          Icon(
                            segments[i].$3,
                            size: 15.sp,
                            color: i == index ? palette.onGold : palette.muted,
                          ),
                          Gap(5.w),
                        ],
                        Flexible(
                          child: AnimatedDefaultTextStyle(
                            duration: StoreMotion.fast,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w800,
                              color: i == index
                                  ? palette.onGold
                                  : palette.muted,
                            ),
                            child: Text(
                              segments[i].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    if (!expand) return SizedBox(width: 44.w * count + 6.w, child: track(44.w));
    return LayoutBuilder(
      builder: (context, constraints) =>
          track((constraints.maxWidth - 6.w) / count),
    );
  }
}

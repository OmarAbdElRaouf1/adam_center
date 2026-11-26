import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Section heading: bold title over a short gold stroke, with an optional
/// "See all" pill on the end side.
class HomeSectionTitle extends StatelessWidget {
  const HomeSectionTitle({
    super.key,
    required this.title,
    this.padding,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final EdgeInsetsGeometry? padding;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 21.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    height: 1.3,
                    color: palette.ink,
                  ),
                ),
                Gap(6.h),
                Container(
                  width: 34.w,
                  height: 3.h,
                  decoration: BoxDecoration(
                    gradient: palette.accentGradient,
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                ),
              ],
            ),
          ),
          if (actionLabel != null)
            Pressable(
              onTap: onAction,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
                decoration: BoxDecoration(
                  color: palette.goldSoft,
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: palette.gold,
                      ),
                    ),
                    Gap(4.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 15.sp,
                      color: palette.gold,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

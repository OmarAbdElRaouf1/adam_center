import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';

/// "Home › Current page" trail; tapping Home pops back to the root.
class StoreBreadcrumb extends StatelessWidget {
  const StoreBreadcrumb({super.key, this.current, this.padding});

  final String? current;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = TextStyle(
      fontSize: 13.sp,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    );

    return Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Pressable(
            onTap: () => popToStoreRoot(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.home_rounded, size: 15.sp, color: palette.gold),
                Gap(4.w),
                Text('Home'.tr(), style: style.copyWith(color: palette.gold)),
              ],
            ),
          ),
          if (current != null) ...[
            Gap(4.w),
            Icon(
              Icons.chevron_right_rounded,
              size: 16.sp,
              color: palette.subtle,
            ),
            Gap(4.w),
            Flexible(
              child: Text(
                current!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(color: palette.muted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

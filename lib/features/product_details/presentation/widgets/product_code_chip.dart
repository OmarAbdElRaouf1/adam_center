import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/custom_snack_bar.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// The product code, readable at a glance: a labelled chip with the code in
/// bold ink. Tapping it copies the code (handy when ordering by phone).
class ProductCodeChip extends StatelessWidget {
  const ProductCodeChip({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: () {
        Clipboard.setData(ClipboardData(text: code));
        showCustomSnackBar(
          context,
          'Code copied'.tr(),
          icon: Icons.copy_rounded,
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: palette.gold.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_2_rounded, size: 17.sp, color: palette.gold),
            Gap(6.w),
            Text(
              '${'Product Code'.tr()}: ',
              style: TextStyle(fontSize: 13.sp, color: palette.muted),
            ),
            Text(
              context.localizeDigits(code),
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: palette.ink,
              ),
            ),
            Gap(6.w),
            Icon(Icons.copy_rounded, size: 14.sp, color: palette.subtle),
          ],
        ),
      ),
    );
  }
}

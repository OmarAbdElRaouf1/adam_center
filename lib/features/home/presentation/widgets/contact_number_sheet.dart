import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/contact_launcher.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Lets the customer choose which store number to call / WhatsApp. Returns
/// the only number straight away when there is just one, or null when the
/// sheet is dismissed.
Future<String?> pickContactNumber(
  BuildContext context, {
  bool whatsApp = false,
}) async {
  if (contactPhoneNumbers.length == 1) return contactPhoneNumbers.first;
  final palette = context.palette;
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: palette.background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose a number'.tr(),
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
                color: palette.ink,
              ),
            ),
            Gap(14.h),
            for (final number in contactPhoneNumbers) ...[
              _NumberTile(number: number, whatsApp: whatsApp),
              Gap(10.h),
            ],
          ],
        ),
      ),
    ),
  );
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({required this.number, required this.whatsApp});

  final String number;
  final bool whatsApp;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = whatsApp ? const Color(0xFF25D366) : palette.gold;
    return Pressable(
      onTap: () => Navigator.pop(context, number),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: palette.border.withValues(alpha: 0.7)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20.r,
              backgroundColor: color.withValues(alpha: 0.12),
              child: whatsApp
                  ? FaIcon(FontAwesomeIcons.whatsapp, size: 20.sp, color: color)
                  : Icon(Icons.phone_rounded, size: 20.sp, color: color),
            ),
            Gap(14.w),
            Text(
              number,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: palette.ink,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded, color: palette.subtle),
          ],
        ),
      ),
    );
  }
}

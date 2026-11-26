import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

class AccountInfoFields extends StatelessWidget {
  const AccountInfoFields({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.phoneController,
    required this.emailController,
  });

  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;

  @override
  Widget build(BuildContext context) {
    final fields = [
      ('First Name'.tr(), Icons.person_outline_rounded, firstNameController),
      ('Last Name'.tr(), Icons.badge_outlined, lastNameController),
      ('Phone'.tr(), Icons.phone_outlined, phoneController),
      ('Email'.tr(), Icons.alternate_email_rounded, emailController),
    ];
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < fields.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 64.w,
                color: palette.border.withValues(alpha: 0.6),
              ),
            Reveal(
              index: i,
              child: _AccountInfoField(
                hintText: fields[i].$1,
                icon: fields[i].$2,
                controller: fields[i].$3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A read-only info row — purely for display, the user can't type into it
/// (no [TextFormField], so there's no focus/cursor/keyboard to trigger).
class _AccountInfoField extends StatelessWidget {
  const _AccountInfoField({
    required this.hintText,
    required this.icon,
    required this.controller,
  });

  final String hintText;
  final IconData icon;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final value = controller.text;
    final palette = context.palette;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: palette.goldSoft,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, size: 18.sp, color: palette.gold),
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hintText,
                  style: TextStyle(fontSize: 11.5.sp, color: palette.muted),
                ),
                Text(
                  value.isEmpty ? '—' : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

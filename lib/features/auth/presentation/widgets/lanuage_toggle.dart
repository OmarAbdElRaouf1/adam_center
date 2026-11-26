import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Glass pill on the auth hero switching Arabic / English.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final isEnglish = context.locale.languageCode == 'en';

    return Pressable(
      onTap: () => context.setLocale(
        isEnglish ? const Locale('ar') : const Locale('en'),
      ),
      scale: 0.9,
      child: Container(
        height: 40.w,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.translate_rounded,
              color: context.palette.goldLight,
              size: 17.sp,
            ),
            Gap(6.w),
            Text(
              isEnglish ? 'عربي' : 'EN',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.sp,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

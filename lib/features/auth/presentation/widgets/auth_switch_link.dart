import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.actionLabel,
    required this.onPressed,
  });

  final String question;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            question,
            style: TextStyle(fontSize: 14.5.sp, color: palette.muted),
          ),
          SizedBox(width: 6.w),
          Pressable(
            onTap: onPressed,
            child: Text(
              actionLabel,
              style: TextStyle(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w800,
                color: palette.gold,
                decoration: TextDecoration.underline,
                decorationColor: palette.gold.withValues(alpha: 0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

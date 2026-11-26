import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_logo.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Top of every auth screen, drawn on the dark hero: the emblem inside a
/// glowing gold ring, then the title and subtitle.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.topRow,
  });

  final String title;
  final String? subtitle;
  final Widget? topRow;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        ?topRow,
        Gap(8.h),
        Reveal(
          offset: 16,
          child: Container(
            padding: EdgeInsets.all(5.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: palette.accentGradient,
              boxShadow: [
                BoxShadow(
                  color: palette.goldLight.withValues(alpha: 0.4),
                  blurRadius: 40.r,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Hero(
              tag: 'store-logo',
              child: StoreLogo(size: 118.w, circular: true),
            ),
          ),
        ),
        Gap(22.h),
        Reveal(
          index: 1,
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              if (subtitle != null) ...[
                Gap(6.h),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: palette.goldLight.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

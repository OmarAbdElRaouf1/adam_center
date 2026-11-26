import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Profile banner: initials in a gold ring on a deep ink card.
class AccountHeader extends StatelessWidget {
  const AccountHeader({super.key, required this.name, this.subtitle});

  final String name;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: palette.nightGradient,
        borderRadius: BorderRadius.circular(26.r),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              gradient: palette.accentGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: palette.goldLight.withValues(alpha: 0.4),
                  blurRadius: 18.r,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 32.r,
              backgroundColor: const Color(0xFF26201A),
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w800,
                  color: palette.goldLight,
                ),
              ),
            ),
          ),
          Gap(16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? '—' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.white.withValues(alpha: 0.6),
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

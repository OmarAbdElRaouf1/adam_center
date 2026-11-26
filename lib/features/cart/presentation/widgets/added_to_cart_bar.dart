import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/cart/presentation/views/cart_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// "Added to cart" bar floating at the bottom (above the page's bottom bar)
/// with a shortcut to the cart. Replaces the previous one, so quick
/// repeated adds don't stack up.
void showAddedToCart(BuildContext context) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final palette = context.palette;
  final onBar = context.isDarkMode ? palette.ink : Colors.white;

  void openCart() {
    messenger.hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartView()),
    );
  }

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: context.isDarkMode ? palette.surfaceAlt : palette.cta,
        elevation: 6,
        duration: const Duration(seconds: 3),
        margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
        padding: EdgeInsets.fromLTRB(14.w, 4.h, 6.w, 4.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        content: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: const Color(0xFF4ADE80),
              size: 22.sp,
            ),
            Gap(10.w),
            Expanded(
              child: Text(
                'Added to Cart'.tr(),
                style: TextStyle(
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.w700,
                  color: onBar,
                ),
              ),
            ),
            // A plain button instead of SnackBarAction, which doesn't
            // always get the tap on screens with their own gestures.
            Pressable(
              onTap: openCart,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Cart'.tr(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: palette.goldLight,
                      ),
                    ),
                    Gap(4.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16.sp,
                      color: palette.goldLight,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
}

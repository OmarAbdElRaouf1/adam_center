import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Pill stepper: remove (a trash can at one unit) · quantity · add.
class CartQuantityStepper extends StatelessWidget {
  const CartQuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    Widget button(IconData icon, VoidCallback onTap, {Color? color}) =>
        Pressable(
          onTap: onTap,
          scale: 0.82,
          haptic: true,
          child: Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(
              color: palette.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 6.r,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: Icon(icon, size: 17.sp, color: color ?? palette.ink),
          ),
        );

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(
            quantity <= 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            onDecrement,
            color: quantity <= 1 ? palette.danger : null,
          ),
          SizedBox(
            width: 34.w,
            child: AnimatedSwitcher(
              duration: StoreMotion.fast,
              transitionBuilder: (child, animation) => SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.6),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Text(
                context.localizeDigits('$quantity'),
                key: ValueKey(quantity),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: palette.ink,
                ),
              ),
            ),
          ),
          button(Icons.add_rounded, onIncrement),
        ],
      ),
    );
  }
}

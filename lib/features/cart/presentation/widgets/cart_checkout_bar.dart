import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/cart/data/models/cart_model.dart';
import 'package:the_one_test/features/cart/presentation/manager/cart_bloc/cart_bloc.dart';
import 'package:the_one_test/features/checkout/presentation/views/checkout_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Sheet pinned to the bottom of the cart: item count, total and the
/// checkout button.
class CartCheckoutBar extends StatelessWidget {
  const CartCheckoutBar({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocBuilder<CartBloc, BaseState<CartItemModel>>(
      bloc: getIt<CartBloc>(),
      builder: (context, state) {
        final items = state.items;
        final subtotal = items.subtotal;
        final pieces = items.fold<int>(0, (sum, i) => sum + i.salesQuantity);

        return Container(
          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 14.h),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
            border: Border(
              top: BorderSide(color: palette.border.withValues(alpha: 0.7)),
            ),
            boxShadow: [
              BoxShadow(
                color: palette.shadow,
                blurRadius: 30.r,
                offset: Offset(0, -8.h),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Grand Total'.tr(),
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: palette.muted,
                            ),
                          ),
                          Text(
                            context.localizeDigits('$pieces ${'pieces'.tr()}'),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: palette.subtle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: StoreMotion.medium,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        context.localizeDigits(
                          '${subtotal.toStringAsFixed(0)} ${'EGP'.tr()}',
                        ),
                        key: ValueKey(subtotal),
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                Gap(14.h),
                StoreButton(
                  label: 'Complete Order'.tr(),
                  icon: Icons.lock_outline_rounded,
                  onPressed: items.isEmpty
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckoutView(subtotal: subtotal),
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

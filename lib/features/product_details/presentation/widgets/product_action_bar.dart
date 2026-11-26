import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:shimmer/shimmer.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/custom_snack_bar.dart';
import 'package:the_one_test/features/cart/data/models/cart_model.dart';
import 'package:the_one_test/features/cart/presentation/manager/cart_bloc/cart_bloc.dart';
import 'package:the_one_test/features/cart/presentation/views/cart_view.dart';
import 'package:the_one_test/features/cart/presentation/widgets/added_to_cart_bar.dart';
import 'package:the_one_test/features/cart/presentation/widgets/cart_flight.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

class ProductActionBar extends StatelessWidget {
  const ProductActionBar({
    super.key,
    required this.productId,
    required this.barCode,
    required this.stockQuantity,
    this.image = '',
  });

  final int productId;
  final String barCode;
  final int stockQuantity;

  /// Product photo that flies into the cart icon on the first add.
  final String image;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocBuilder<CartBloc, BaseState<CartItemModel>>(
      bloc: getIt<CartBloc>(),
      builder: (context, state) {
        final index = state.items.indexWhere(
          (item) => item.productID == productId,
        );
        final quantity = index >= 0 ? state.items[index].salesQuantity : 0;
        final isLoading =
            state.isLoading && state.metadata['productId'] == productId;
        final atStockLimit = quantity >= stockQuantity;

        void add() {
          if (atStockLimit) {
            showCustomSnackBar(
              context,
              'Maximum available stock reached'.tr(),
              icon: Icons.info_outline,
              iconColor: Colors.amber,
            );
            return;
          }
          if (quantity == 0) flyToCart(context, image);
          getIt<CartBloc>().add(IncrementItem(productId, barCode));
          showAddedToCart(context);
        }

        final Widget child;
        if (stockQuantity <= 0) {
          child = Container(
            key: const ValueKey('out'),
            height: 56.h,
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.remove_shopping_cart_outlined,
                  color: palette.muted,
                  size: 20.sp,
                ),
                Gap(10.w),
                Text(
                  'Out of Stock'.tr(),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: palette.muted,
                  ),
                ),
              ],
            ),
          );
        } else if (quantity == 0) {
          child = StoreButton(
            key: const ValueKey('add'),
            label: 'Add to Cart'.tr(),
            icon: Icons.shopping_bag_outlined,
            isLoading: isLoading,
            onPressed: add,
          );
        } else {
          child = Row(
            key: const ValueKey('stepper'),
            children: [
              Container(
                height: 56.h,
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                decoration: BoxDecoration(
                  color: palette.surfaceAlt,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Row(
                  children: [
                    _StepButton(
                      icon: quantity == 1
                          ? Icons.delete_outline_rounded
                          : Icons.remove_rounded,
                      onTap: () => getIt<CartBloc>().add(
                        DeleteCartItem(productId, barCode),
                      ),
                    ),
                    SizedBox(
                      width: 40.w,
                      child: AnimatedSwitcher(
                        duration: StoreMotion.fast,
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: isLoading
                            ? Shimmer.fromColors(
                                key: const ValueKey('l'),
                                period: const Duration(milliseconds: 1100),
                                baseColor: palette.ink.withValues(alpha: 0.25),
                                highlightColor: palette.ink,
                                child: Text(
                                  context.localizeDigits('$quantity'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
                                ),
                              )
                            : Text(
                                context.localizeDigits('$quantity'),
                                key: ValueKey(quantity),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  color: palette.ink,
                                ),
                              ),
                      ),
                    ),
                    _StepButton(icon: Icons.add_rounded, onTap: add),
                  ],
                ),
              ),
              Gap(12.w),
              Expanded(
                child: StoreButton(
                  label: 'View Cart'.tr(),
                  icon: Icons.arrow_outward_rounded,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartView()),
                  ),
                ),
              ),
            ],
          );
        }

        return AnimatedSwitcher(
          duration: StoreMotion.medium,
          switchInCurve: StoreMotion.curve,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.96, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: child,
        );
      },
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: onTap,
      scale: 0.85,
      haptic: true,
      child: Container(
        width: 42.w,
        height: 42.w,
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20.sp, color: palette.ink),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/custom_snack_bar.dart';
import 'package:the_one_test/features/cart/data/models/cart_model.dart';
import 'package:the_one_test/features/cart/presentation/manager/cart_bloc/cart_bloc.dart';
import 'package:the_one_test/features/cart/presentation/widgets/added_to_cart_bar.dart';
import 'package:the_one_test/features/cart/presentation/widgets/cart_flight.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Cart control on a product card: a round "add" button that flies the
/// photo into the cart; once the product is in the cart it becomes a small
/// − count + counter (− turns into delete at one piece).
class CardCartButton extends StatelessWidget {
  const CardCartButton({super.key, required this.product});

  final Map<String, String> product;

  @override
  Widget build(BuildContext context) {
    final productId = int.tryParse(product['id'] ?? '') ?? 0;
    final stock = int.tryParse(product['quantity'] ?? '') ?? 0;
    return BlocBuilder<CartBloc, BaseState<CartItemModel>>(
      bloc: getIt<CartBloc>(),
      builder: (context, state) {
        final index = state.items.indexWhere((i) => i.productID == productId);
        final quantity = index >= 0 ? state.items[index].salesQuantity : 0;
        final loading =
            state.isLoading && state.metadata['productId'] == productId;

        // Both states stay pinned to the card's end edge while they swap
        // (the default switcher centres the small button inside the wider
        // counter, so it jumped to the middle and back), and the width
        // eases between them instead of snapping.
        return AnimatedSize(
          duration: StoreMotion.medium,
          curve: StoreMotion.curve,
          alignment: AlignmentDirectional.centerEnd,
          child: AnimatedSwitcher(
            duration: StoreMotion.medium,
            switchInCurve: StoreMotion.curve,
            switchOutCurve: Curves.easeIn,
            layoutBuilder: (current, previous) => Stack(
              alignment: AlignmentDirectional.centerEnd,
              children: [...previous, ?current],
            ),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: 0.7, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            child: quantity > 0
                ? Wiggle(
                    key: const ValueKey('counter'),
                    trigger: quantity,
                    onMount: true,
                    child: _Counter(
                      product: product,
                      quantity: quantity,
                      stock: stock,
                      loading: loading,
                    ),
                  )
                : _AddButton(
                    key: const ValueKey('add'),
                    product: product,
                    inStock: stock > 0,
                  ),
          ),
        );
      },
    );
  }
}

void _increment(BuildContext context, Map<String, String> product) =>
    getIt<CartBloc>().add(
      IncrementItem(
        int.tryParse(product['id'] ?? '') ?? 0,
        product['barCode'] ?? '',
      ),
    );

class _AddButton extends StatelessWidget {
  const _AddButton({super.key, required this.product, required this.inStock});

  final Map<String, String> product;
  final bool inStock;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      scale: 0.85,
      onTap: () {
        if (!inStock) {
          showCustomSnackBar(
            context,
            'Out of Stock'.tr(),
            icon: Icons.info_outline,
            iconColor: Colors.amber,
          );
          return;
        }
        HapticFeedback.mediumImpact();
        final images = (product['images'] ?? '').split('|');
        flyToCart(
          context,
          images.first.isNotEmpty ? images.first : product['image'] ?? '',
        );
        _increment(context, product);
        showAddedToCart(context);
      },
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: inStock ? palette.cta : palette.surfaceAlt,
          shape: BoxShape.circle,
        ),
        child: Icon(
          inStock
              ? Icons.add_shopping_cart_rounded
              : Icons.remove_shopping_cart_outlined,
          size: 18.sp,
          color: !inStock
              ? palette.subtle
              : context.isDarkMode
              ? palette.onCta
              : palette.goldLight,
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    required this.product,
    required this.quantity,
    required this.stock,
    required this.loading,
  });

  final Map<String, String> product;
  final int quantity;
  final int stock;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final count = Text(
      context.localizeDigits('$quantity'),
      key: ValueKey(quantity),
      style: TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w800,
        color: palette.ink,
      ),
    );
    return Container(
      height: 36.w,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: quantity == 1
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            onTap: () {
              quantity == 1
                  ? HapticFeedback.heavyImpact()
                  : HapticFeedback.selectionClick();
              getIt<CartBloc>().add(
                DeleteCartItem(
                  int.tryParse(product['id'] ?? '') ?? 0,
                  product['barCode'] ?? '',
                ),
              );
            },
          ),
          SizedBox(
            width: 26.w,
            child: Center(
              child: loading
                  ? Shimmer.fromColors(
                      baseColor: palette.ink.withValues(alpha: 0.25),
                      highlightColor: palette.ink,
                      child: count,
                    )
                  : AnimatedSwitcher(
                      duration: StoreMotion.fast,
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: count,
                    ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            filled: true,
            onTap: () {
              if (quantity >= stock) {
                showCustomSnackBar(
                  context,
                  'Maximum available stock reached'.tr(),
                  icon: Icons.info_outline,
                  iconColor: Colors.amber,
                );
                return;
              }
              HapticFeedback.selectionClick();
              _increment(context, product);
            },
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: onTap,
      scale: 0.82,
      child: Container(
        width: 30.w,
        height: 30.w,
        decoration: BoxDecoration(
          color: filled ? palette.cta : palette.surface,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 16.sp,
          color: filled
              ? (context.isDarkMode ? palette.onCta : palette.goldLight)
              : palette.ink,
        ),
      ),
    );
  }
}

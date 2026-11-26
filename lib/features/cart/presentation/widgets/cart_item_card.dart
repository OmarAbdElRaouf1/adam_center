import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/custom_snack_bar.dart';
import 'package:the_one_test/features/cart/data/models/cart_model.dart';
import 'package:the_one_test/features/cart/presentation/manager/cart_bloc/cart_bloc.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_network_image.dart';

import 'cart_quantity_stepper.dart';

class CartItemCard extends StatelessWidget {
  const CartItemCard({super.key, required this.item});

  final CartItemModel item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final lineTotal = item.price * item.salesQuantity;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: palette.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 18.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: SizedBox(
              width: 92.w,
              height: 104.w,
              child: StoreNetworkImage(url: item.productImage),
            ),
          ),
          Gap(14.w),
          Expanded(
            child: SizedBox(
              height: 104.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.localizeDigits(item.productName),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                      color: palette.ink,
                    ),
                  ),
                  Gap(2.h),
                  Text(
                    context.localizeDigits(
                      '${item.price.toStringAsFixed(0)} ${'EGP'.tr()}',
                    ),
                    style: TextStyle(fontSize: 12.5.sp, color: palette.muted),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: StoreMotion.fast,
                          child: Text(
                            context.localizeDigits(
                              '${lineTotal.toStringAsFixed(0)} ${'EGP'.tr()}',
                            ),
                            key: ValueKey(lineTotal),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              color: palette.gold,
                            ),
                          ),
                        ),
                      ),
                      CartQuantityStepper(
                        quantity: item.salesQuantity,
                        onIncrement: () {
                          if (item.salesQuantity >= item.stockQuantity) {
                            showCustomSnackBar(
                              context,
                              'Maximum available stock reached'.tr(),
                              icon: Icons.info_outline,
                              iconColor: Colors.amber,
                            );
                            return;
                          }
                          getIt<CartBloc>().add(
                            IncrementItem(item.productID, item.barCode),
                          );
                        },
                        onDecrement: () => getIt<CartBloc>().add(
                          DeleteCartItem(item.productID, item.barCode),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

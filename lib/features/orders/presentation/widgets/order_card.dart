import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/orders/data/models/order_model.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = TextStyle(
      fontSize: 11.5.sp,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.3,
      color: palette.subtle,
    );

    return StoreCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
            child: Row(
              children: [
                Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    color: palette.goldSoft,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    size: 20.sp,
                    color: palette.gold,
                  ),
                ),
                Gap(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${'Order Number'.tr()} ${context.localizeDigits(order.orderNumber)}',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      Text(
                        context.localizeDigits(order.date),
                        style: TextStyle(fontSize: 12.sp, color: palette.muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: order.status.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    order.status.label.tr(),
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w800,
                      color: order.status.color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: palette.border.withValues(alpha: 0.6)),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (order.items.isNotEmpty) ...[
                  Text('Order Items'.tr(), style: label),
                  Gap(6.h),
                  for (final item in order.items)
                    Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Container(
                              width: 5.w,
                              height: 5.w,
                              decoration: BoxDecoration(
                                color: palette.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Gap(8.w),
                          Expanded(
                            child: Text(
                              context.localizeDigits(_itemName(context, item)),
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                height: 1.5,
                                color: palette.ink,
                              ),
                            ),
                          ),
                          Gap(8.w),
                          Text(
                            context.localizeDigits(
                              '×${_formatQuantity(item.quantity)}',
                            ),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w800,
                              color: palette.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Gap(10.h),
                ],
                Text('Delivery Address'.tr(), style: label),
                Gap(4.h),
                Text(
                  context.localizeDigits(order.address),
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.5,
                    color: palette.muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: palette.surfaceAlt.withValues(alpha: 0.6),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(22.r),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Total Price'.tr(),
                  style: TextStyle(fontSize: 13.sp, color: palette.muted),
                ),
                const Spacer(),
                Text(
                  context.localizeDigits(
                    '${order.totalPrice.toStringAsFixed(2)} ${'EGP'.tr()}',
                  ),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: palette.gold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _itemName(BuildContext context, OrderItemModel item) {
    final preferred = context.isArabic ? item.arName : item.enName;
    return preferred.isNotEmpty ? preferred : item.arName;
  }

  String _formatQuantity(num quantity) => quantity == quantity.truncate()
      ? quantity.toInt().toString()
      : quantity.toString();
}

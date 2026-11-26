import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/account/presentation/manager/account_cubit/account_cubit.dart';
import 'package:the_one_test/features/auth/data/models/user_model.dart';
import 'package:the_one_test/features/checkout/presentation/views/choose_address_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';

/// Card under the cart items: the delivery address, or a prompt to add one.
/// Tapping it opens the address picker.
class CartDeliveryBar extends StatelessWidget {
  const CartDeliveryBar({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // AccountCubit is a shared, app-wide singleton — reading it here via
    // `bloc:` means an address change made anywhere else shows up here
    // immediately too.
    return BlocBuilder<AccountCubit, UserModel?>(
      bloc: getIt<AccountCubit>(),
      builder: (context, user) {
        final location = [
          user?.regionName,
          user?.districtName,
        ].whereType<String>().where((s) => s.isNotEmpty).join(', ');

        return StoreCard(
          padding: EdgeInsets.all(14.w),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChooseAddressView()),
          ),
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
                  Icons.local_shipping_outlined,
                  color: palette.gold,
                  size: 21.sp,
                ),
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.isEmpty
                          ? 'Add your address to calculate shipping'.tr()
                          : 'Deliver to'.tr(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: location.isEmpty ? 13.5.sp : 12.sp,
                        fontWeight: location.isEmpty
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: location.isEmpty ? palette.ink : palette.muted,
                      ),
                    ),
                    if (location.isNotEmpty)
                      Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: palette.subtle),
            ],
          ),
        );
      },
    );
  }
}

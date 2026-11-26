import 'package:easy_localization/easy_localization.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_feedback.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';
import 'package:the_one_test/features/home/presentation/widgets/suggested_products_section.dart';

class CartEmpty extends StatelessWidget {
  const CartEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StoreEmptyState(
          icon: Icons.shopping_bag_outlined,
          title: 'Your cart is empty'.tr(),
          message:
              'Add what you want to buy to the cart to see it here and complete your purchase'
                  .tr(),
          actionLabel: 'Start Shopping Now'.tr(),
          onAction: () => popToStoreRoot(context),
        ),
        const SuggestedProductsSection(),
      ],
    );
  }
}

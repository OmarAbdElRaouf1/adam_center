import 'package:easy_localization/easy_localization.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_segmented.dart';

class OrdersTabToggle extends StatelessWidget {
  const OrdersTabToggle({
    super.key,
    required this.showPrevious,
    required this.onChanged,
  });

  final bool showPrevious;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return StoreSegmented<bool>(
      expand: true,
      height: 46,
      value: showPrevious,
      segments: [
        (false, 'My Current Orders'.tr(), Icons.local_shipping_outlined),
        (true, 'My Previous Orders'.tr(), Icons.history_rounded),
      ],
      onChanged: onChanged,
    );
  }
}

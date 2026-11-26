import 'package:easy_localization/easy_localization.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/theme/store_theme.dart';

class PriceRow extends StatelessWidget {
  const PriceRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final double value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = TextStyle(
      fontSize: emphasized ? 20.sp : 14.5.sp,
      fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500,
      color: emphasized ? palette.ink : palette.muted,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(
            context.localizeDigits('${value.toStringAsFixed(2)} ${'EGP'.tr()}'),
            style: style.copyWith(
              color: emphasized ? palette.gold : palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

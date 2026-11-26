import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_list_view_item.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Horizontal strip of product cards (first 10), sliding in one by one.
class HomeListView extends StatelessWidget {
  const HomeListView({super.key, required this.products});

  final List<Map<String, String>> products;

  @override
  Widget build(BuildContext context) {
    final visible = products.length > 10 ? products.sublist(0, 10) : products;
    // Height comes from the tallest card instead of a screen-height fraction:
    // a card's content (discount, long name, larger system font) varies, so
    // any fixed height eventually overflows.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0) Gap(14.w),
              SizedBox(
                key: ValueKey(visible[i]['id']),
                width: (context.screenWidth * 0.43).clamp(150.0, 230.0),
                child: Reveal(
                  index: i,
                  axis: Axis.horizontal,
                  child: HomeListViewItem(product: visible[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

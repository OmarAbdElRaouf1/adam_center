import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/shimmer_skeletons.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_section_title.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_list_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/more_products_grid_view.dart';

class HomeProductSection extends StatelessWidget {
  const HomeProductSection({
    super.key,
    required this.title,
    this.gap = 20,
    this.products,
    this.isLoading = false,
  });

  final String title;
  final double gap;
  final List<Map<String, String>>? products;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    // A section with nothing to show is left out rather than shown empty.
    if (!isLoading && (products == null || products!.isEmpty)) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionTitle(
          title: title,
          actionLabel: 'See All'.tr(),
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  MoreProductsGridView(title: title, products: products),
            ),
          ),
        ),
        Gap(gap.h),
        if (isLoading)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: ProductListShimmer(height: context.screenHeight * 0.33),
          )
        else
          HomeListView(products: products!),
      ],
    );
  }
}

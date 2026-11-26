import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/models/item_model.dart';
import 'package:the_one_test/core/widgets/shimmer_skeletons.dart';
import 'package:the_one_test/features/category_products/data/models/item_model_x.dart';
import 'package:the_one_test/features/category_products/presentation/manager/product_bloc/product_bloc.dart';
import 'package:the_one_test/features/category_products/presentation/widgets/category_products_grid.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_section_title.dart';
import 'package:the_one_test/features/internet/presentation/widgets/on_reconnect.dart';

/// "You may also like": a grid of random store products, placed under an
/// empty cart / favorites list so the page still leads somewhere. Must sit
/// inside a scroll view (the grid is shrink-wrapped).
class SuggestedProductsSection extends StatelessWidget {
  const SuggestedProductsSection({super.key, this.itemCount = 10});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<ProductBloc>()..add(const GetSuggestedProductsEvent()),
      child: Builder(
        builder: (context) => OnReconnect(
          onReconnect: () {
            final bloc = context.read<ProductBloc>();
            if (bloc.state.isFailure) {
              bloc.add(const GetSuggestedProductsEvent());
            }
          },
          child: BlocBuilder<ProductBloc, BaseState<ItemModel>>(
            builder: (context, state) {
              final items = state.items
                  .take(itemCount)
                  .map((item) => item.toProductMap())
                  .toList();
              if (!state.isLoading && items.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Gap(12.h),
                  HomeSectionTitle(title: 'You may also like'.tr()),
                  Gap(6.h),
                  if (state.isLoading)
                    Padding(
                      padding: EdgeInsets.all(18.w),
                      child: const ProductGridShimmer(itemCount: 4),
                    )
                  else
                    CategoryProductsGrid(
                      products: items,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 24.h),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

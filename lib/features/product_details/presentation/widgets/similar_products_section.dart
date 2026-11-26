import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/models/item_model.dart';
import 'package:the_one_test/core/widgets/shimmer_skeletons.dart';
import 'package:the_one_test/features/category_products/data/models/item_model_x.dart';
import 'package:the_one_test/features/category_products/presentation/manager/product_bloc/product_bloc.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_list_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_section_title.dart';
import 'package:the_one_test/features/internet/presentation/widgets/on_reconnect.dart';

/// Horizontal row of products like this one: same category first, topped
/// up with other store products (see [GetSimilarProductsEvent]).
class SimilarProductsSection extends StatelessWidget {
  const SimilarProductsSection({
    super.key,
    required this.productId,
    required this.categoryId,
  });

  final int productId;
  final int? categoryId;

  GetSimilarProductsEvent get _event => GetSimilarProductsEvent(
    excludeProductId: productId,
    categoryId: categoryId,
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProductBloc>()..add(_event),
      child: Builder(
        builder: (context) => OnReconnect(
          onReconnect: () {
            final bloc = context.read<ProductBloc>();
            if (bloc.state.isFailure) bloc.add(_event);
          },
          child: BlocBuilder<ProductBloc, BaseState<ItemModel>>(
            builder: (context, state) {
              final items = state.items
                  .map((item) => item.toProductMap())
                  .toList();

              if (!state.isLoading && items.isEmpty) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeSectionTitle(title: 'Similar Products'.tr()),
                  Gap(20.h),
                  if (state.isLoading)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: ProductListShimmer(
                        height: context.screenWidth * 0.8,
                      ),
                    )
                  else
                    HomeListView(products: items),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

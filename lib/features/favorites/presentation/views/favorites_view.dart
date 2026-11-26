import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/models/item_model.dart';
import 'package:the_one_test/features/category_products/data/models/item_model_x.dart';
import 'package:the_one_test/features/category_products/presentation/widgets/category_products_grid.dart';
import 'package:the_one_test/features/favorites/presentation/manager/favorite_bloc/favorite_bloc.dart';
import 'package:the_one_test/features/home/presentation/widgets/suggested_products_section.dart';
import 'package:the_one_test/features/home/presentation/views/root_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_bottom_nav_bar.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_chat_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_header.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_pull_to_refresh.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_feedback.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({super.key, this.embedded = false});

  /// Built as a tab inside RootView, which supplies the scaffold, drawer
  /// and bottom nav.
  final bool embedded;

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  @override
  void initState() {
    super.initState();
    getIt<FavoriteBloc>().add(const FetchFavorites());
    if (widget.embedded) RootView.tab.addListener(_onTabChanged);
  }

  // As a tab: refresh whenever it is opened again.
  void _onTabChanged() {
    if (RootView.tab.value == HomeTab.favorites) {
      getIt<FavoriteBloc>().add(const FetchFavorites());
    }
  }

  @override
  void dispose() {
    RootView.tab.removeListener(_onTabChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(
      children: [
        StoreHeader(showMenu: widget.embedded),
        Gap(20.h),
        Reveal(child: StorePageTitle(title: 'Favorites'.tr())),
        Expanded(
          child: StorePullToRefresh(
            onRefresh: () {
              final bloc = getIt<FavoriteBloc>()..add(const FetchFavorites());
              return untilLoaded(bloc);
            },
            builder: (controller) =>
                BlocBuilder<FavoriteBloc, BaseState<ItemModel>>(
                  bloc: getIt<FavoriteBloc>(),
                  builder: (context, state) {
                    // if (state.isLoading || state.isInitial) {
                    //   return const ListRowShimmer(itemCount: 3);
                    // }
                    if (state.isFailure) {
                      return StoreFailure(
                        state: state,
                        errorMessage: state.errorMessage ?? '',
                        onRetry: () =>
                            getIt<FavoriteBloc>().add(const FetchFavorites()),
                      );
                    }
                    if (state.items.isEmpty) {
                      return ListView(
                        controller: controller,
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          _EmptyFavorites(),
                          SuggestedProductsSection(),
                        ],
                      );
                    }

                    return CategoryProductsGrid(
                      controller: controller,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 100.h),
                      products: state.items
                          .map((item) => item.toProductMap())
                          .toList(),
                    );
                  },
                ),
          ),
        ),
      ],
    );
    if (widget.embedded) return body;
    return Scaffold(
      key: ValueKey(context.locale.languageCode),
      floatingActionButton: const HomeChatButton(),
      body: body,
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return StoreEmptyState(
      icon: Icons.favorite_border_rounded,
      title: 'No favorites yet'.tr(),
      message: 'Add products to your favorites to see them here'.tr(),
      actionLabel: 'Go to Store'.tr(),
      onAction: () => popToStoreRoot(context),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:the_one_test/core/services/service_locator/service_locator.dart';
import 'package:the_one_test/core/widgets/custom_snack_bar.dart';

import 'package:the_one_test/features/cart/presentation/manager/cart_bloc/cart_bloc.dart';

import 'package:the_one_test/features/category_products/presentation/manager/category_bloc/category_bloc.dart';

import 'package:the_one_test/features/favorites/presentation/views/favorites_view.dart';
import 'package:the_one_test/features/home/presentation/views/categories_view.dart';
import 'package:the_one_test/features/home/presentation/views/home_view.dart';
import 'package:the_one_test/features/home/presentation/views/search_view.dart';

import '../widgets/app_drawer.dart';
import '../widgets/home_bottom_nav_bar.dart';
import '../widgets/home_chat_button.dart';

class RootView extends StatefulWidget {
  const RootView({super.key});

  // Routes currently showing a RootView, so inner pages can pop back to
  // home by identity (see popToStoreRoot).
  static final Set<Route<dynamic>> _routes = {};

  static bool isRootRoute(Route<dynamic> route) => _routes.contains(route);

  /// The selected bottom-nav tab (see openStoreTab).
  static final tab = ValueNotifier<HomeTab>(HomeTab.home);

  @override
  State<RootView> createState() => _RootViewState();
}

class _RootViewState extends State<RootView> {
  DateTime? _lastBackPressTime;
  Route<dynamic>? _route;

  // Tabs are built the first time they're opened, then kept alive.
  final _visited = <HomeTab>{HomeTab.home};

  Widget _tabPage(HomeTab tab) => switch (tab) {
    HomeTab.home => const HomeView(),
    HomeTab.favorites => const FavoritesView(embedded: true),
    HomeTab.categories => const CategoriesView(embedded: true),
    HomeTab.search => const SearchView(embedded: true),
  };

  @override
  void initState() {
    super.initState();
    RootView.tab.value = HomeTab.home;

    // Fetch cart once when RootView is initialized.
    getIt<CartBloc>().add(const FetchCartItems());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route != _route) {
      if (_route != null) RootView._routes.remove(_route);
      _route = route;
      RootView._routes.add(route);
    }
  }

  @override
  void dispose() {
    if (_route != null) RootView._routes.remove(_route);
    super.dispose();
  }

  void _handleBack(BuildContext context) {
    // Back on another tab returns to Home first.
    if (RootView.tab.value != HomeTab.home) {
      RootView.tab.value = HomeTab.home;
      return;
    }
    final now = DateTime.now();

    if (_lastBackPressTime == null ||
        now.difference(_lastBackPressTime!) > const Duration(seconds: 3)) {
      _lastBackPressTime = now;

      showCustomSnackBar(
        context,
        'Press back again to exit'.tr(),
        icon: Icons.info_outline,
        iconColor: Colors.white70,
      );

      return;
    }

    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CategoryBloc>()..add(const GetMainCategoriesEvent()),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          _handleBack(context);
        },
        child: ValueListenableBuilder<HomeTab>(
          valueListenable: RootView.tab,
          builder: (context, tab, _) {
            _visited.add(tab);
            return Scaffold(
              extendBody: true,
              drawer: const AppDrawer(),
              body: IndexedStack(
                index: HomeTab.values.indexOf(tab),
                children: [
                  for (final t in HomeTab.values)
                    _visited.contains(t)
                        ? _tabPage(t)
                        : const SizedBox.shrink(),
                ],
              ),
              floatingActionButton: const HomeChatButton(),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.endFloat,
              bottomNavigationBar: HomeBottomNavBar(current: tab),
            );
          },
        ),
      ),
    );
  }
}

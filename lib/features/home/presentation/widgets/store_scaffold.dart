import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/views/root_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/app_drawer.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_bottom_nav_bar.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_chat_button.dart';

/// Pops back to the home screen ([RootView]). Not `route.isFirst`: with an
/// initial route like '/rootView' Flutter pushes an (undefined) '/' route
/// beneath it, and AppRouter's routes carry no names to match on.
void popToStoreRoot(BuildContext context) {
  openStoreTab(context, HomeTab.home);
}

/// Shows [tab] in the home screen's tab bar: pops any inner pages back to
/// [RootView] and switches its tab, so the bottom nav stays where it is
/// instead of a new page sliding in over it.
void openStoreTab(BuildContext context, HomeTab tab) {
  FocusManager.instance.primaryFocus?.unfocus();
  Navigator.popUntil(
    context,
    (route) => RootView.isRootRoute(route) || route.isFirst,
  );
  RootView.tab.value = tab;
}

/// Scaffold for the store's inner pages: the shared drawer, bottom nav and
/// chat button. Pass [bottomNavigationBar] to replace the nav (e.g. the
/// product page's add-to-cart bar).
class StoreScaffold extends StatelessWidget {
  const StoreScaffold({
    super.key,
    required this.body,
    this.currentTab,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.embedded = false,
  });

  final Widget body;
  final HomeTab? currentTab;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;

  /// Shown as a tab inside [RootView], which already supplies the scaffold,
  /// drawer, bottom nav and chat button — only [body] is built.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    if (embedded) return body;
    return Scaffold(
      extendBody: true,
      drawer: const AppDrawer(),
      body: body,
      bottomNavigationBar:
          bottomNavigationBar ?? HomeBottomNavBar(current: currentTab),
      floatingActionButton: floatingActionButton ?? const HomeChatButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

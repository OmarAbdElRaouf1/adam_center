import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/cart/data/models/cart_model.dart';
import 'package:the_one_test/features/cart/presentation/manager/cart_bloc/cart_bloc.dart';
import 'package:the_one_test/features/cart/presentation/widgets/cart_flight.dart';
import 'package:the_one_test/features/cart/presentation/views/cart_view.dart';
import 'package:the_one_test/features/home/presentation/views/root_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_logo.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Frosted top bar of the store's pages: back / menu on the start side, the
/// emblem in the middle and a page-specific [action] on the end side.
/// [bottom] (e.g. a search field) sits under the row on the same glass.
class StoreHeader extends StatelessWidget {
  const StoreHeader({
    super.key,
    this.action,
    this.bottom,
    this.showMenu = true,
    this.padForStatusBar = true,
  });

  final Widget? action;
  final Widget? bottom;

  /// False on pages without the drawer.
  final bool showMenu;

  /// False when the header is already placed under the status bar.
  final bool padForStatusBar;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Not on RootView's tabs: its route has an (undefined) '/' route under
    // it, so canPop alone would show a back button there too.
    final route = ModalRoute.of(context);
    final canPop =
        Navigator.canPop(context) &&
        !(route != null && RootView.isRootRoute(route));
    final top = padForStatusBar ? MediaQuery.paddingOf(context).top : 0.0;

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: EdgeInsets.fromLTRB(18.w, top + 8.h, 18.w, 12.h),
          decoration: BoxDecoration(
            color: palette.background.withValues(alpha: 0.82),
            border: Border(
              bottom: BorderSide(
                color: palette.border.withValues(alpha: 0.6),
                width: 0.8,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 52.h,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Hero(
                      tag: 'store-logo',
                      child: StoreLogo(size: 48.h),
                    ),
                    PositionedDirectional(
                      start: 0,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (canPop)
                            StoreIconButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              iconSize: 18,
                              tooltip: 'Back'.tr(),
                              onTap: () => Navigator.maybePop(context),
                            ),
                          if (canPop && showMenu) Gap(10.w),
                          if (showMenu)
                            StoreIconButton(
                              icon: Icons.notes_rounded,
                              onTap: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                Scaffold.of(context).openDrawer();
                              },
                            ),
                        ],
                      ),
                    ),
                    if (action != null)
                      PositionedDirectional(end: 0, child: action!),
                  ],
                ),
              ),
              if (bottom != null) ...[Gap(12.h), bottom!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Header [StoreHeader.action] that opens a page-specific sheet (sorting).
class StoreHeaderFilterAction extends StatelessWidget {
  const StoreHeaderFilterAction({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return StoreIconButton(icon: Icons.tune_rounded, onTap: onTap);
  }
}

/// Header [StoreHeader.action] showing the cart with its item count.
class StoreHeaderCartAction extends StatelessWidget {
  const StoreHeaderCartAction({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, BaseState<CartItemModel>>(
      bloc: getIt<CartBloc>(),
      builder: (context, state) => CartFlightTarget(
        child: StoreIconButton(
          icon: Icons.shopping_bag_outlined,
          badge: cartCount(state),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartView()),
          ),
        ),
      ),
    );
  }
}

/// Total pieces in the cart.
int cartCount(BaseState<CartItemModel> state) =>
    state.items.fold<int>(0, (sum, item) => sum + item.salesQuantity);

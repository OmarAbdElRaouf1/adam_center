import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/cart/data/models/cart_model.dart';
import 'package:the_one_test/features/cart/presentation/manager/cart_bloc/cart_bloc.dart';
import 'package:the_one_test/features/cart/presentation/widgets/cart_flight.dart';
import 'package:the_one_test/features/cart/presentation/views/cart_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_header.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';

enum HomeTab { home, favorites, categories, search }

/// Floating frosted dock: four tabs around a raised gold cart button. The
/// active tab grows a gold pill with its label.
class HomeBottomNavBar extends StatelessWidget {
  const HomeBottomNavBar({super.key, this.current});

  /// Highlighted tab; null on pages that aren't a tab of their own.
  final HomeTab? current;

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = context.isDarkMode;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final dock = dark ? palette.surface : palette.cta;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        0,
        16.w,
        safeBottom > 0 ? safeBottom * 0.6 : 14.h,
      ),
      child: SizedBox(
        height: 86.h,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30.r),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: 70.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  decoration: BoxDecoration(
                    color: dock.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(
                      color: palette.goldLight.withValues(
                        alpha: dark ? 0.16 : 0.14,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      _NavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: 'Home Tab'.tr(),
                        active: current == HomeTab.home,
                        onTap: () => openStoreTab(context, HomeTab.home),
                      ),
                      _NavItem(
                        icon: Icons.grid_view_outlined,
                        activeIcon: Icons.grid_view_rounded,
                        label: 'Categories'.tr(),
                        active: current == HomeTab.categories,
                        onTap: () => openStoreTab(context, HomeTab.categories),
                      ),
                      SizedBox(width: 72.w),
                      _NavItem(
                        icon: Icons.favorite_border_rounded,
                        activeIcon: Icons.favorite_rounded,
                        label: 'Favorites'.tr(),
                        active: current == HomeTab.favorites,
                        onTap: () => openStoreTab(context, HomeTab.favorites),
                      ),
                      _NavItem(
                        icon: Icons.search_rounded,
                        activeIcon: Icons.manage_search_rounded,
                        label: 'Search'.tr(),
                        active: current == HomeTab.search,
                        onTap: () => openStoreTab(context, HomeTab.search),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: _CartButton(onTap: () => _push(context, const CartView())),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final idle = Colors.white.withValues(alpha: 0.55);

    return Expanded(
      child: Pressable(
        onTap: onTap,
        scale: 0.88,
        child: Semantics(
          button: true,
          selected: active,
          label: label,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: StoreMotion.medium,
                curve: StoreMotion.curve,
                padding: EdgeInsets.symmetric(
                  horizontal: active ? 16.w : 8.w,
                  vertical: 6.h,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? palette.goldLight.withValues(alpha: 0.16)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: AnimatedSwitcher(
                  duration: StoreMotion.fast,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    active ? activeIcon : icon,
                    key: ValueKey(active),
                    size: 24.sp,
                    color: active ? palette.goldLight : idle,
                  ),
                ),
              ),
              AnimatedSize(
                duration: StoreMotion.medium,
                curve: StoreMotion.curve,
                child: active
                    ? Padding(
                        padding: EdgeInsets.only(top: 3.h),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: palette.goldLight,
                            height: 1.1,
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocBuilder<CartBloc, BaseState<CartItemModel>>(
      bloc: getIt<CartBloc>(),
      builder: (context, state) {
        final count = cartCount(state);
        return Pressable(
          onTap: onTap,
          scale: 0.88,
          haptic: true,
          // Preferred over the header's cart icon when both are on screen.
          child: CartFlightTarget(
            priority: 1,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 64.w,
                  height: 64.w,
                  decoration: BoxDecoration(
                    gradient: palette.accentGradient,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.background, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: palette.goldLight.withValues(alpha: 0.45),
                        blurRadius: 20.r,
                        offset: Offset(0, 8.h),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: palette.onAccent,
                    size: 27.sp,
                  ),
                ),
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: CountBadge(count: count, size: 20),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:gap/gap.dart';
import 'package:the_one_test/core/bloc/theme_bloc/theme_bloc.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/routing/routes.dart';
import 'package:the_one_test/features/account/presentation/manager/account_cubit/account_cubit.dart';
import 'package:the_one_test/features/account/presentation/views/account_view.dart';
import 'package:the_one_test/features/auth/data/models/user_model.dart';
import 'package:the_one_test/features/category_products/data/models/category_model.dart';
import 'package:the_one_test/features/category_products/presentation/manager/category_bloc/category_bloc.dart';
import 'package:the_one_test/features/category_products/presentation/manager/category_selection_cubit/category_selection_cubit.dart';
import 'package:the_one_test/features/checkout/presentation/views/choose_address_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_bottom_nav_bar.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';
import 'package:the_one_test/features/home/presentation/widgets/contact_launcher.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_logo.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_segmented.dart';
import 'package:the_one_test/features/menu/data/datasource/info_pages_datasource.dart';
import 'package:the_one_test/features/menu/presentation/views/info_images_view.dart';
import 'package:the_one_test/features/menu/presentation/widgets/menu_version_footer.dart';
import 'package:the_one_test/features/orders/presentation/views/previous_orders_view.dart';

void _openTab(BuildContext context, HomeTab tab) {
  Navigator.pop(context);
  openStoreTab(context, tab);
}

void _openPage(BuildContext context, Widget page) {
  Navigator.pop(context);
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

Future<void> _logout(BuildContext context) async {
  Navigator.pop(context);
  await getIt<AccountCubit>().logout();
  if (!context.mounted) return;
  Navigator.pushNamedAndRemoveUntil(
    context,
    Routes.loginView,
    (route) => false,
  );
}

/// Side menu: profile card, quick account actions, categories, info pages
/// and the language / appearance (light · dark · auto) settings. Its rows
/// cascade in every time it opens.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    var order = 0;
    Widget item(Widget child) =>
        Reveal(index: order++, offset: 18, child: child);

    return Drawer(
      width: (context.screenWidth * 0.84).clamp(280.0, 420.0),
      backgroundColor: palette.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          end: Radius.circular(32.r),
        ).resolve(Directionality.of(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        padding: EdgeInsets.only(bottom: 24.h),
        children: [
          const _DrawerHeader(),
          Gap(18.h),
          item(const _AccountActions()),
          item(_SectionTitle('Browse'.tr())),
          item(const _DrawerCategories()),
          item(_SectionTitle('Information'.tr())),
          item(
            _DrawerGroup(
              children: [
                _DrawerRow(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Contact Us'.tr(),
                  onTap: () {
                    Navigator.pop(context);
                    openWhatsApp(context);
                  },
                ),
                _DrawerRow(
                  icon: Icons.storefront_outlined,
                  label: 'About Us'.tr(),
                  onTap: () => _openPage(
                    context,
                    InfoImagesView(
                      title: 'About Us'.tr(),
                      fetcher: () => getIt<InfoPagesDatasource>().getAboutUs(),
                    ),
                  ),
                ),
                _DrawerRow(
                  icon: Icons.shield_outlined,
                  label: 'Privacy Policy'.tr(),
                  onTap: () => _openPage(
                    context,
                    InfoImagesView(
                      title: 'Privacy Policy'.tr(),
                      fetcher: () =>
                          getIt<InfoPagesDatasource>().getPrivacyPolicy(),
                    ),
                  ),
                ),
                _DrawerRow(
                  icon: Icons.help_outline_rounded,
                  label: 'FAQ'.tr(),
                  onTap: () => _openPage(
                    context,
                    StorePage(
                      title: 'FAQ'.tr(),
                      child: Center(
                        child: Text(
                          'Coming soon'.tr(),
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: palette.gold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                for (final number in contactPhoneNumbers)
                  _DrawerRow(
                    icon: Icons.phone_outlined,
                    label: number,
                    labelDirection: TextDirection.ltr,
                    onTap: () => callNumber(number),
                  ),
              ],
            ),
          ),
          item(_SectionTitle('Settings'.tr())),
          item(
            BlocBuilder<AccountCubit, UserModel?>(
              bloc: getIt<AccountCubit>(),
              builder: (context, user) => _DrawerGroup(
                children: [
                  const _LanguageRow(),
                  const _AppearanceRow(),
                  if (user != null) const _LogoutRow(),
                ],
              ),
            ),
          ),
          Gap(20.h),
          const MenuVersionFooter(),
        ],
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocBuilder<AccountCubit, UserModel?>(
      bloc: getIt<AccountCubit>(),
      builder: (context, user) {
        final isGuest = user == null;
        final isArabic = context.locale.languageCode == 'ar';
        final name = isGuest
            ? 'Guest'.tr()
            : (isArabic
                      ? (user.arabicName ?? user.englishName)
                      : (user.englishName ?? user.arabicName)) ??
                  '';
        final email = user?.email ?? '';

        return Container(
          padding: EdgeInsets.fromLTRB(
            22.w,
            MediaQuery.paddingOf(context).top + 18.h,
            22.w,
            24.h,
          ),
          decoration: BoxDecoration(
            gradient: palette.nightGradient,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30.r)),
            border: context.isDarkMode
                ? Border(
                    bottom: BorderSide(
                      color: palette.gold.withValues(alpha: 0.3),
                    ),
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StoreLogo(size: 44.w),
                  const Spacer(),
                  Pressable(
                    onTap: () => Navigator.pop(context),
                    scale: 0.88,
                    child: Container(
                      width: 38.w,
                      height: 38.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                    ),
                  ),
                ],
              ),
              Gap(22.h),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(2.5.w),
                    decoration: BoxDecoration(
                      gradient: palette.accentGradient,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 28.r,
                      backgroundColor: const Color(0xFF26201A),
                      child: Text(
                        name.isEmpty
                            ? '?'
                            : name.characters.first.toUpperCase(),
                        style: TextStyle(
                          color: palette.goldLight,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Gap(14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isGuest ? 'Welcome'.tr() : 'Welcome back'.tr(),
                          style: TextStyle(
                            color: palette.goldLight,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (email.isNotEmpty)
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12.5.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (isGuest) ...[
                Gap(18.h),
                Pressable(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, Routes.loginView);
                  },
                  child: Container(
                    height: 46.h,
                    decoration: BoxDecoration(
                      gradient: palette.accentGradient,
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Login'.tr(),
                          style: TextStyle(
                            color: palette.onAccent,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Gap(10.w),
                        Icon(
                          Icons.login_rounded,
                          color: palette.onAccent,
                          size: 20.sp,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Profile / addresses / orders / favorites as four square shortcuts.
class _AccountActions extends StatelessWidget {
  const _AccountActions();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccountCubit, UserModel?>(
      bloc: getIt<AccountCubit>(),
      builder: (context, user) {
        final actions = [
          if (user != null) ...[
            (
              Icons.person_outline_rounded,
              'Profile'.tr(),
              () => _openPage(context, const AccountView()),
            ),
            (
              Icons.receipt_long_outlined,
              'My Orders'.tr(),
              () => _openPage(context, const PreviousOrdersView()),
            ),
            (
              Icons.location_on_outlined,
              'Address Book'.tr(),
              () => _openPage(context, const ChooseAddressView()),
            ),
          ],
          (
            Icons.favorite_border_rounded,
            'Favorites'.tr(),
            () => _openTab(context, HomeTab.favorites),
          ),
        ];

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) Gap(10.w),
                Expanded(
                  child: _ActionTile(
                    icon: actions[i].$1,
                    label: actions[i].$2,
                    onTap: actions[i].$3,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 4.w),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: palette.border.withValues(alpha: 0.7)),
        ),
        child: Column(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: palette.goldSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 19.sp, color: palette.gold),
            ),
            Gap(8.h),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 10.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: palette.subtle,
        ),
      ),
    );
  }
}

/// Rounded card holding a column of rows separated by hairlines.
class _DrawerGroup extends StatelessWidget {
  const _DrawerGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border.withValues(alpha: 0.7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 60.w,
                color: palette.border.withValues(alpha: 0.6),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.labelDirection,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final TextDirection? labelDirection;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tint = color ?? palette.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
        child: Row(
          children: [
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                color: (color ?? palette.gold).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 17.sp, color: color ?? palette.gold),
            ),
            Gap(12.w),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: labelDirection,
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w600,
                    color: tint,
                  ),
                ),
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20.sp,
                  color: palette.subtle,
                ),
          ],
        ),
      ),
    );
  }
}

class _DrawerCategories extends StatelessWidget {
  const _DrawerCategories();

  void _openCategory(BuildContext context, int? id) {
    if (id != null) getIt<CategorySelectionCubit>().select(id);
    _openTab(context, HomeTab.categories);
  }

  @override
  Widget build(BuildContext context) {
    // Inner pages are pushed routes outside RootView's CategoryBloc, so the
    // drawer loads its own copy.
    return BlocProvider(
      create: (_) => getIt<CategoryBloc>()..add(const GetMainCategoriesEvent()),
      child: BlocBuilder<CategoryBloc, BaseState<ParentCategoryModel>>(
        builder: (context, state) {
          return AnimatedSize(
            duration: StoreMotion.medium,
            curve: StoreMotion.curve,
            alignment: Alignment.topCenter,
            child: _DrawerGroup(
              children: [
                _DrawerRow(
                  icon: Icons.grid_view_rounded,
                  label: 'All Categories'.tr(),
                  onTap: () => _openCategory(context, null),
                ),
                for (final category in state.items)
                  _DrawerRow(
                    icon: Icons.diamond_outlined,
                    label: category.title,
                    onTap: () => _openCategory(context, category.id),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow();

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return _DrawerRow(
      icon: Icons.translate_rounded,
      label: 'Language'.tr(),
      trailing: StoreSegmented<String>(
        value: isArabic ? 'ar' : 'en',
        segments: const [('ar', 'ع', null), ('en', 'EN', null)],
        onChanged: (code) => context.setLocale(Locale(code)),
      ),
    );
  }
}

/// Light / Dark / Auto (follows the phone's setting).
class _AppearanceRow extends StatelessWidget {
  const _AppearanceRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16.w, 13.h, 16.w, 14.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: context.palette.gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.palette_outlined,
                      size: 17.sp,
                      color: context.palette.gold,
                    ),
                  ),
                  Gap(12.w),
                  Text(
                    'Appearance'.tr(),
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w600,
                      color: context.palette.ink,
                    ),
                  ),
                ],
              ),
              Gap(12.h),
              StoreSegmented<ThemeMode>(
                expand: true,
                value: state.themeMode,
                segments: [
                  (ThemeMode.light, 'Light'.tr(), Icons.light_mode_outlined),
                  (ThemeMode.dark, 'Dark'.tr(), Icons.dark_mode_outlined),
                  (
                    ThemeMode.system,
                    'Auto'.tr(),
                    Icons.brightness_auto_outlined,
                  ),
                ],
                onChanged: (mode) =>
                    context.read<ThemeBloc>().add(ThemeChanged(mode)),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Logout row (only built for signed-in users).
class _LogoutRow extends StatelessWidget {
  const _LogoutRow();

  @override
  Widget build(BuildContext context) {
    return _DrawerRow(
      icon: Icons.logout_rounded,
      label: 'Logout'.tr(),
      color: context.palette.danger,
      trailing: const SizedBox.shrink(),
      onTap: () => _logout(context),
    );
  }
}

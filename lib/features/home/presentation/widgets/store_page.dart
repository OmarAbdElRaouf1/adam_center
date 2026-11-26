import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_chat_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_breadcrumb.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_header.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Inner page without the bottom nav (checkout, account, orders, …): the
/// frosted header, a large page title with a "Home ›" trail, then [child]
/// filling the rest. [bottomBar] pins a sheet to the bottom.
class StorePage extends StatelessWidget {
  const StorePage({
    super.key,
    required this.title,
    required this.child,
    this.bottomBar,
  });

  final String title;
  final Widget child;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const HomeChatButton(),
      bottomNavigationBar: bottomBar,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            const StoreHeader(showMenu: false),
            Gap(20.h),
            Reveal(child: StorePageTitle(title: title)),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// "Home ›" trail over a large serif-weight page title.
class StorePageTitle extends StatelessWidget {
  const StorePageTitle({super.key, required this.title, this.parent});

  final String title;
  final String? parent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StoreBreadcrumb(current: parent, padding: EdgeInsets.zero),
          Gap(4.h),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 26.sp,
              fontWeight: FontWeight.w800,
              height: 1.25,
              letterSpacing: -0.3,
              color: context.palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded section surface used on the inner pages.
class StoreCard extends StatelessWidget {
  const StoreCard({super.key, required this.child, this.padding, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final card = Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: palette.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 24.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: child,
    );
    return onTap == null ? card : Pressable(onTap: onTap, child: card);
  }
}

/// Section heading on the inner pages: a short gold bar before the text.
class StoreSectionLabel extends StatelessWidget {
  const StoreSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 18.h,
          decoration: BoxDecoration(
            gradient: palette.accentGradient,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        Gap(10.w),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: palette.ink,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/constant/end_points.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/category_products/presentation/manager/product_bloc/product_bloc.dart';
import 'package:the_one_test/features/home/presentation/widgets/fetched_banner_section.dart';
import 'package:the_one_test/features/home/presentation/widgets/fetched_product_section.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_section_title.dart';
import 'package:the_one_test/features/home/presentation/widgets/parent_category_preview_list.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/text_banner.dart';

class HomeViewBody extends StatelessWidget {
  const HomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    var order = 0;
    Widget section(Widget child) => Reveal(index: order++, child: child);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Gap(22.h),
        section(const _Greeting()),
        Gap(18.h),
        section(const TextBanner()),
        Gap(24.h),
        section(FetchedBannerSlider(endpoint: EndPoints.bannerOne)),
        Gap(32.h),
        section(HomeSectionTitle(title: 'Shop by Category'.tr())),
        Gap(18.h),
        section(const ParentCategoryPreviewList()),
        Gap(24.h),
        section(
          FetchedProductSection(
            title: 'New Products'.tr(),
            event: const GetNewProductsEvent(),
            gap: 16,
          ),
        ),
        Gap(20.h),
        FetchedBannerSlider(endpoint: EndPoints.bannerTwo),
        Gap(32.h),
        FetchedProductSection(
          title: 'Best Sellers'.tr(),
          event: const GetBestSellersEvent(),
          gap: 16,
        ),
        Gap(20.h),
        FetchedProductSection(
          title: 'Discounted Products'.tr(),
          event: const GetBiggestDiscountProductsEvent(),
          gap: 16,
        ),
        Gap(20.h),
        FetchedBannerSlider(endpoint: EndPoints.bannerThree),
      ],
    );
  }
}

/// "Adam Center" eyebrow over a two-tone headline.
class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 18.w, height: 1.5, color: palette.gold),
              Gap(8.w),
              Text(
                'Malki Scarf'.tr(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: palette.gold,
                ),
              ),
            ],
          ),
          Gap(6.h),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${'Discover'.tr()} '),
                TextSpan(
                  text: 'the collection'.tr(),
                  style: TextStyle(color: palette.gold),
                ),
              ],
            ),
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
              height: 1.25,
              letterSpacing: -0.4,
              color: palette.ink,
            ),
          ),
          Gap(4.h),
          Text(
            'Curated pieces, delivered to your door'.tr(),
            style: TextStyle(fontSize: 14.sp, color: palette.muted),
          ),
        ],
      ),
    );
  }
}

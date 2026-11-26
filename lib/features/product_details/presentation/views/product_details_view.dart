import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/local/user_session_datasource.dart';
import 'package:the_one_test/features/favorites/presentation/widgets/favorite_toggle_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_list_view_item.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_header.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';
import 'package:the_one_test/features/product_details/data/datasource/product_details_datasource.dart';
import 'package:the_one_test/features/product_details/presentation/manager/product_reviews_cubit/product_reviews_cubit.dart';
import 'package:the_one_test/features/product_details/presentation/manager/product_video_cubit/product_video_cubit.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_action_bar.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_code_chip.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_rating_summary.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/reviews/product_reviews_section.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_description_section.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_image_gallery.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/similar_products_section.dart';

/// Product page: the photos fill the top edge to edge with glass buttons
/// floating over them; the details sit on a sheet that rises over the
/// photos, and the add-to-cart bar is pinned to the bottom.
class ProductDetailsView extends StatefulWidget {
  const ProductDetailsView({super.key, required this.product});

  final Map<String, String> product;

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView> {
  final _scrollController = ScrollController();
  final _offset = ValueNotifier<double>(0);
  late final _productId = int.tryParse(widget.product['id'] ?? '') ?? 0;
  late final ProductDetailsDatasource _datasource =
      ProductDetailsDatasourceImpl(
        getIt<GenericDataSource>(),
        getIt<UserSessionCache>(),
      );

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(
      () => _offset.value = _scrollController.offset,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final product = widget.product;
    final productId = _productId;
    final images = (product['images'] ?? '')
        .split('|')
        .where((image) => image.isNotEmpty)
        .toList();
    final galleryImages = images.isNotEmpty ? images : [product['image'] ?? ''];
    final color = product['color'] ?? '';
    final size = product['size'] ?? '';
    final stockQuantity = int.tryParse(product['quantity'] ?? '') ?? 0;
    final discount = productDiscountPercent(product);
    final galleryHeight = context.screenWidth * 1.12;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProductReviewsCubit(_datasource, productId)..load(),
        ),
        BlocProvider(
          create: (_) => ProductVideoCubit(_datasource, productId)..load(),
        ),
      ],
      child: StoreScaffold(
        bottomNavigationBar: _BottomBar(
          child: ProductActionBar(
            productId: productId,
            barCode: product['barCode'] ?? '',
            stockQuantity: stockQuantity,
            image: galleryImages.first,
          ),
        ),
        floatingActionButton: _ScrollTopButton(
          offset: _offset,
          onTap: () => _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
          ),
        ),
        body: Builder(
          // The body's own context: its bottom padding includes the bar the
          // page scrolls behind.
          builder: (context) => Stack(
            children: [
              SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + 32.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Parallax: the photos drift at half the scroll speed.
                    ValueListenableBuilder<double>(
                      valueListenable: _offset,
                      builder: (context, offset, child) => Transform.translate(
                        offset: Offset(
                          0,
                          offset.clamp(0, galleryHeight) * 0.45,
                        ),
                        child: child,
                      ),
                      child: BlocBuilder<ProductVideoCubit, BaseState<String>>(
                        builder: (context, video) => ProductImageGallery(
                          images: galleryImages,
                          height: galleryHeight,
                          heroTag: product['heroTag'],
                          videoUrl: video.data,
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(0, -34.h),
                      child: Container(
                        decoration: BoxDecoration(
                          color: palette.background,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(34.r),
                          ),
                        ),
                        padding: EdgeInsets.only(top: 12.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 44.w,
                                height: 4.h,
                                decoration: BoxDecoration(
                                  color: palette.border,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                              ),
                            ),
                            Gap(18.h),
                            Reveal(
                              child: _Summary(
                                product: product,
                                discount: discount,
                                stockQuantity: stockQuantity,
                              ),
                            ),
                            if (color.isNotEmpty || size.isNotEmpty) ...[
                              Gap(22.h),
                              Reveal(
                                index: 1,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                  ),
                                  child: Row(
                                    children: [
                                      if (color.isNotEmpty)
                                        Expanded(
                                          child: _OptionTile(
                                            icon: Icons.palette_outlined,
                                            title: 'Color'.tr(),
                                            value: color,
                                          ),
                                        ),
                                      if (color.isNotEmpty && size.isNotEmpty)
                                        Gap(12.w),
                                      if (size.isNotEmpty)
                                        Expanded(
                                          child: _OptionTile(
                                            icon: Icons.straighten_rounded,
                                            title: 'Size'.tr(),
                                            value: size,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            Gap(22.h),
                            Reveal(
                              index: 2,
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                child: ProductDescriptionSection(
                                  description: product['description'] ?? '',
                                ),
                              ),
                            ),
                            const ProductReviewsSection(),
                            Gap(30.h),
                            SimilarProductsSection(
                              productId: productId,
                              categoryId: int.tryParse(
                                product['categoryId'] ?? '',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _FloatingBar(
                offset: _offset,
                fadeAt: galleryHeight - 140.h,
                productId: productId,
                isFavorite: product['isFavorite'] == 'true',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Name, SKU, price and stock.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.product,
    required this.discount,
    required this.stockQuantity,
  });

  final Map<String, String> product;
  final int discount;
  final int stockQuantity;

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
              _StockBadge(quantity: stockQuantity),
              const Spacer(),
            ],
          ),
          if ((product['code'] ?? '').isNotEmpty) ...[
            Gap(12.h),
            ProductCodeChip(code: product['code']!),
          ],
          Gap(14.h),
          Text(
            product['name'] ?? '',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              height: 1.3,
              letterSpacing: -0.2,
              color: palette.ink,
            ),
          ),
          const ProductRatingSummary(),
          Gap(14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(child: ProductPriceText(product: product, fontSize: 28)),
              if (discount > 0) ...[
                Gap(12.w),
                DiscountRibbon(percent: discount),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Back / favorite / cart buttons floating over the photos. A frosted bar
/// fades in behind them once the photos have scrolled away.
class _FloatingBar extends StatelessWidget {
  const _FloatingBar({
    required this.offset,
    required this.fadeAt,
    required this.productId,
    required this.isFavorite,
  });

  final ValueNotifier<double> offset;
  final double fadeAt;
  final int productId;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final top = MediaQuery.paddingOf(context).top;

    return ValueListenableBuilder<double>(
      valueListenable: offset,
      builder: (context, value, _) {
        final t = ((value - fadeAt) / 80).clamp(0.0, 1.0);
        return Container(
          padding: EdgeInsets.fromLTRB(18.w, top + 8.h, 18.w, 10.h),
          decoration: BoxDecoration(
            color: palette.background.withValues(alpha: 0.94 * t),
            border: Border(
              bottom: BorderSide(
                color: palette.border.withValues(alpha: 0.6 * t),
                width: 0.8,
              ),
            ),
          ),
          child: Row(
            children: [
              StoreIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                iconSize: 18,
                onTap: () => Navigator.maybePop(context),
              ),
              const Spacer(),
              FavoriteToggleButton(
                productId: productId,
                initialIsFavorite: isFavorite,
                size: 26.sp,
              ),
              Gap(10.w),
              const StoreHeaderCartAction(),
            ],
          ),
        );
      },
    );
  }
}

class _ScrollTopButton extends StatelessWidget {
  const _ScrollTopButton({required this.offset, required this.onTap});

  final ValueNotifier<double> offset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: offset,
      builder: (context, value, _) => AnimatedScale(
        scale: value > 600 ? 1 : 0,
        duration: StoreMotion.medium,
        curve: StoreMotion.spring,
        child: StoreIconButton(
          icon: Icons.arrow_upward_rounded,
          size: 50,
          color: context.palette.onGold,
          background: context.palette.gold,
          onTap: onTap,
        ),
      ),
    );
  }
}

/// How many pieces are left: green when available, amber when running low,
/// red when sold out.
class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.quantity});

  final int quantity;

  static const _lowStockThreshold = 5;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final count = context.localizeDigits(quantity.toString());
    final (color, label) = switch (quantity) {
      <= 0 => (palette.danger, 'Out of Stock'.tr()),
      <= _lowStockThreshold => (
        palette.warning,
        'Only {} left in stock'.tr(args: [count]),
      ),
      _ => (palette.success, 'In stock: {}'.tr(args: [count])),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PulseDot(color: color),
          Gap(8.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small dot with a soft ring pulsing out of it.
class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color});

  final Color color;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 14.w,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 6.w + 8.w * _controller.value,
              height: 6.w + 8.w * _controller.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(
                  alpha: 0.35 * (1 - _controller.value),
                ),
              ),
            ),
            Container(
              width: 6.w,
              height: 6.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The product's single variant value (it is one SKU), e.g. its color.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: palette.goldSoft,
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(icon, size: 18.sp, color: palette.gold),
          ),
          Gap(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11.5.sp, color: palette.muted),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 14.h),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        border: Border(
          top: BorderSide(color: palette.border.withValues(alpha: 0.7)),
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 30.r,
            offset: Offset(0, -8.h),
          ),
        ],
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

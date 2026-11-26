import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/cart/presentation/widgets/card_cart_button.dart';
import 'package:the_one_test/features/favorites/presentation/widgets/favorite_toggle_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_network_image.dart';
import 'package:the_one_test/features/product_details/presentation/views/product_details_view.dart';

/// Product card: framed photo (swipeable when there are several) with a
/// discount ribbon and a heart, the name, the price and an add-to-cart
/// button that turns into a counter ([CardCartButton]). Tapping it opens the product, the photo flying into place.
class HomeListViewItem extends StatelessWidget {
  const HomeListViewItem({super.key, required this.product, this.onTap});

  final Map<String, String> product;

  /// Replaces the default "open the product page".
  final VoidCallback? onTap;

  void _open(BuildContext context, String heroTag) {
    if (onTap != null) return onTap!();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductDetailsView(product: {...product, 'heroTag': heroTag}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final images = (product['images'] ?? '')
        .split('|')
        .where((image) => image.isNotEmpty)
        .toList();
    if (images.isEmpty) images.add(product['image'] ?? '');

    // Unique per card on screen: the same product can sit in two sections.
    final heroTag = 'product-${product['id']}-${identityHashCode(context)}';
    final discount = productDiscountPercent(product);

    return Pressable(
      onTap: () => _open(context, heroTag),
      child: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: palette.border.withValues(alpha: 0.7)),
          boxShadow: [
            BoxShadow(
              color: palette.shadow,
              blurRadius: 20.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        padding: EdgeInsets.all(8.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 0.86,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18.r),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      flightShuttleBuilder: roundedPhotoFlight(18.r),
                      child: _CardImages(images: images),
                    ),
                    if (discount > 0)
                      PositionedDirectional(
                        top: 10.h,
                        start: 10.w,
                        child: DiscountRibbon(percent: discount),
                      ),
                    PositionedDirectional(
                      top: 8.h,
                      end: 8.w,
                      child: FavoriteToggleButton(
                        productId: int.tryParse(product['id'] ?? '') ?? 0,
                        initialIsFavorite: product['isFavorite'] == 'true',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Expanded + Spacer: the card is stretched to its row's tallest
            // card (see HomeListView / CategoryProductsGrid), so the price
            // row lines up across the row whatever the name's length.
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(6.w, 12.h, 6.w, 4.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['name'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: palette.ink,
                      ),
                    ),
                    Gap(10.h),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Shrinks rather than overflows when the cart
                        // counter takes the room next to it.
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.bottomStart,
                            child: ProductPriceText(
                              product: product,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        Gap(6.w),
                        CardCartButton(product: product),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Whole-number discount of [product], 0 when it isn't discounted.
int productDiscountPercent(Map<String, String> product) {
  final price = double.tryParse(product['price'] ?? '') ?? 0;
  final discounted = double.tryParse(product['priceAfterDiscount'] ?? '') ?? 0;
  if (price <= 0 || discounted <= 0 || discounted >= price) return 0;
  return ((1 - discounted / price) * 100).round();
}

/// Small gold "-20%" tag.
class DiscountRibbon extends StatelessWidget {
  const DiscountRibbon({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        gradient: context.palette.accentGradient,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        context.localizeDigits('-$percent%'),
        textDirection: TextDirection.ltr,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w800,
          color: context.palette.onAccent,
          height: 1.2,
        ),
      ),
    );
  }
}

/// Current price, with the original struck through next to it when the
/// product is discounted.
class ProductPriceText extends StatelessWidget {
  const ProductPriceText({
    super.key,
    required this.product,
    this.fontSize = 18,
  });

  final Map<String, String> product;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final price = double.tryParse(product['price'] ?? '') ?? 0;
    final discounted =
        double.tryParse(product['priceAfterDiscount'] ?? '') ?? 0;
    final hasDiscount = discounted > 0 && discounted < price;
    String format(double value) =>
        context.localizeDigits(value.toStringAsFixed(0));

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 6.w,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: format(hasDiscount ? discounted : price),
                style: TextStyle(
                  fontSize: fontSize.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: ' ${'EGP'.tr()}',
                style: TextStyle(
                  fontSize: (fontSize * 0.62).sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          style: TextStyle(color: palette.gold, height: 1.2),
        ),
        if (hasDiscount)
          Text(
            format(price),
            style: TextStyle(
              fontSize: (fontSize * 0.66).sp,
              color: palette.subtle,
              decoration: TextDecoration.lineThrough,
              decorationColor: palette.subtle,
              height: 1.4,
            ),
          ),
      ],
    );
  }
}

class _CardImages extends StatefulWidget {
  const _CardImages({required this.images});

  final List<String> images;

  @override
  State<_CardImages> createState() => _CardImagesState();
}

class _CardImagesState extends State<_CardImages> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.images.length == 1) {
      return StoreNetworkImage(url: widget.images.first);
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        PageView.builder(
          itemCount: widget.images.length,
          onPageChanged: (index) => setState(() => _current = index),
          itemBuilder: (_, index) =>
              StoreNetworkImage(url: widget.images[index]),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: StoreDots(
            count: widget.images.length,
            current: _current,
            activeColor: Colors.white,
            inactiveColor: Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

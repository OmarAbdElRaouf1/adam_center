import 'package:carousel_slider/carousel_slider.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/banner_slider_item.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Rounded hero carousel: the centered banner is full size, its neighbours
/// peek in slightly smaller; a pill indicator sits under it.
class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key, required this.banners});

  final List<Map<String, String>> banners;

  static double heightOf(BuildContext context) => context.screenWidth * 0.48;

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    final many = widget.banners.length > 1;

    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: BannerSlider.heightOf(context),
            viewportFraction: many ? 0.88 : 0.9,
            enlargeCenterPage: many,
            enlargeFactor: 0.12,
            autoPlay: many,
            autoPlayInterval: const Duration(seconds: 5),
            autoPlayAnimationDuration: const Duration(milliseconds: 900),
            autoPlayCurve: Curves.easeInOutCubic,
            enableInfiniteScroll: many,
            clipBehavior: Clip.none,
            onPageChanged: (index, _) => setState(() => _current = index),
          ),
          items: widget.banners
              .map((banner) => BannerSliderItem(banner: banner))
              .toList(),
        ),
        if (many) ...[
          SizedBox(height: 14.h),
          StoreDots(count: widget.banners.length, current: _current),
        ],
      ],
    );
  }
}

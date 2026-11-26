import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_network_image.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_gallery_video_page.dart';

/// Edge-to-edge product media: swipe between the photos (tap one to open
/// them full screen) and, when the admin added one, the product video as
/// the second page. The first photo is the [heroTag] target of the card it
/// came from.
class ProductImageGallery extends StatefulWidget {
  const ProductImageGallery({
    super.key,
    required this.images,
    required this.height,
    this.heroTag,
    this.videoUrl,
  });

  final List<String> images;
  final double height;
  final String? heroTag;
  final String? videoUrl;

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  final _pageController = PageController();
  int _currentPage = 0;

  bool get _hasVideo => (widget.videoUrl ?? '').isNotEmpty;

  /// The video sits right after the main photo.
  int get _videoPage => _hasVideo ? 1 : -1;

  int get _pageCount => widget.images.length + (_hasVideo ? 1 : 0);

  int _imageIndexOf(int page) =>
      _hasVideo && page > _videoPage ? page - 1 : page;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openFullScreen(int initialIndex) {
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        transitionDuration: StoreMotion.medium,
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: _FullScreenImageGallery(
            images: widget.images,
            initialIndex: initialIndex,
          ),
        ),
      ),
    );
  }

  Widget _page(int page) {
    if (page == _videoPage) {
      return ProductGalleryVideoPage(
        url: widget.videoUrl!,
        isActive: _currentPage == _videoPage,
      );
    }
    final index = _imageIndexOf(page);
    Widget child = StoreNetworkImage(
      url: widget.images[index],
      placeholder: const StoreImagePlaceholder(iconSize: 54),
    );
    if (index == 0 && widget.heroTag != null) {
      // Same radius as the card's photo frame (HomeListViewItem).
      child = Hero(
        tag: widget.heroTag!,
        flightShuttleBuilder: roundedPhotoFlight(18.r),
        child: child,
      );
    }
    return GestureDetector(onTap: () => _openFullScreen(index), child: child);
  }

  @override
  Widget build(BuildContext context) {
    final hasMultiplePages = _pageCount > 1;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasMultiplePages)
            PageView.builder(
              controller: _pageController,
              itemCount: _pageCount,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) => _page(index),
            )
          else
            _page(0),
          // Soft fade at the top so the floating buttons stay legible.
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment(0, -0.4),
                  colors: [
                    Colors.black.withValues(alpha: 0.28),
                    Colors.black.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          if (hasMultiplePages)
            Positioned(
              bottom: 52.h,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: StoreDots(
                    count: _pageCount,
                    current: _currentPage,
                    activeColor: Colors.white,
                    inactiveColor: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
          // "Video" pill so customers know there's a video and can jump to it.
          if (_hasVideo && _currentPage != _videoPage)
            PositionedDirectional(
              bottom: 50.h,
              start: 18.w,
              child: _VideoPill(
                onTap: () => _pageController.animateToPage(
                  _videoPage,
                  duration: StoreMotion.medium,
                  curve: StoreMotion.curve,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VideoPill extends StatelessWidget {
  const _VideoPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(8.w, 6.h, 12.w, 6.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: palette.accentGradient,
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                size: 16.sp,
                color: palette.onAccent,
              ),
            ),
            Gap(6.w),
            Text(
              'Video'.tr(),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FullScreenImageGallery extends StatefulWidget {
  const _FullScreenImageGallery({
    required this.images,
    required this.initialIndex,
  });

  final List<String> images;
  final int initialIndex;

  @override
  State<_FullScreenImageGallery> createState() =>
      _FullScreenImageGalleryState();
}

class _FullScreenImageGalleryState extends State<_FullScreenImageGallery> {
  late final _pageController = PageController(initialPage: widget.initialIndex);
  late int _currentPage = widget.initialIndex;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasMultipleImages = widget.images.length > 1;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) => InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(
                child: Image.network(
                  widget.images[index],
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey,
                    size: 48.sp,
                  ),
                ),
              ),
            ),
          ),
          if (hasMultipleImages)
            Padding(
              padding: EdgeInsets.only(bottom: 24.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.images.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.symmetric(horizontal: 3.w),
                    width: _currentPage == index ? 16.w : 6.w,
                    height: 6.w,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? StoreColors.dark.gold
                          : Colors.white38,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

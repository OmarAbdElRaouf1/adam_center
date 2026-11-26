import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_video_player_view.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/skeletons/video_skeleton.dart';
import 'package:video_player/video_player.dart';

/// True for links to a video *page* (YouTube, social media) rather than a
/// video file — those can't play in-app and open in their own app instead.
bool isExternalVideoLink(String url) => RegExp(
  r'youtube\.com|youtu\.be|facebook\.com|instagram\.com|tiktok\.com',
).hasMatch(url);

/// The product video as one page of the photo gallery: shows its first
/// frame, tap to play/pause in place, expand button for full screen. It
/// pauses itself when the customer swipes to another page ([isActive]).
class ProductGalleryVideoPage extends StatefulWidget {
  const ProductGalleryVideoPage({
    super.key,
    required this.url,
    required this.isActive,
  });

  final String url;
  final bool isActive;

  @override
  State<ProductGalleryVideoPage> createState() =>
      _ProductGalleryVideoPageState();
}

class _ProductGalleryVideoPageState extends State<ProductGalleryVideoPage> {
  VideoPlayerController? _controller;
  bool _failed = false;

  bool get _external => isExternalVideoLink(widget.url);

  @override
  void initState() {
    super.initState();
    if (_external) return;
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = controller;
    controller
        .initialize()
        .then((_) => mounted ? setState(() {}) : null)
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void didUpdateWidget(ProductGalleryVideoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive) _controller?.pause();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onTap() {
    final controller = _controller;
    if (_external) {
      launchUrl(Uri.parse(widget.url), mode: LaunchMode.externalApplication);
    } else if (controller != null && controller.value.isInitialized) {
      controller.value.isPlaying ? controller.pause() : controller.play();
    }
  }

  void _openFullScreen() {
    _controller?.pause();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductVideoPlayerView(url: widget.url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized;
    return GestureDetector(
      onTap: _onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: palette.nightGradient),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (ready)
              FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: controller.value.size.width,
                  height: controller.value.size.height,
                  child: VideoPlayer(controller),
                ),
              ),
            Center(
              child: _failed
                  ? _Message(
                      icon: Icons.videocam_off_outlined,
                      text: 'Could not play the video'.tr(),
                    )
                  : ready || _external
                  ? _PlayBadge(controller: controller)
                  : const VideoSkeleton(showProgressBar: false),
            ),
            if (ready)
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + 70.h,
                end: 18.w,
                child: Pressable(
                  onTap: _openFullScreen,
                  child: CircleAvatar(
                    radius: 20.r,
                    backgroundColor: Colors.black45,
                    child: Icon(
                      Icons.fullscreen_rounded,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Big gold play button, hidden while the video plays.
class _PlayBadge extends StatelessWidget {
  const _PlayBadge({required this.controller});

  final VideoPlayerController? controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final badge = Container(
      width: 72.w,
      height: 72.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: palette.accentGradient,
      ),
      child: Icon(
        Icons.play_arrow_rounded,
        size: 44.sp,
        color: palette.onAccent,
      ),
    );
    final controller = this.controller;
    if (controller == null) return badge;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (_, value, child) => AnimatedOpacity(
        opacity: value.isPlaying ? 0 : 1,
        duration: StoreMotion.fast,
        child: child,
      ),
      child: badge,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: Colors.white60, size: 44.sp),
      Gap(10.h),
      Text(
        text,
        style: TextStyle(color: Colors.white70, fontSize: 14.sp),
      ),
    ],
  );
}

import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/skeletons/video_skeleton.dart';
import 'package:video_player/video_player.dart';

/// Full-screen black player: tap the video to pause/resume, scrub with the
/// progress bar at the bottom.
class ProductVideoPlayerView extends StatefulWidget {
  const ProductVideoPlayerView({super.key, required this.url});

  final String url;

  @override
  State<ProductVideoPlayerView> createState() => _ProductVideoPlayerViewState();
}

class _ProductVideoPlayerViewState extends State<ProductVideoPlayerView> {
  late final VideoPlayerController _controller =
      VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() {});
          _controller.play();
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() => setState(
    () =>
        _controller.value.isPlaying ? _controller.pause() : _controller.play(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(child: Center(child: _failed ? _error() : _player())),
    );
  }

  Widget _error() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.videocam_off_outlined, color: Colors.white54, size: 48.sp),
      Gap(12.h),
      Text(
        'Could not play the video'.tr(),
        style: TextStyle(color: Colors.white70, fontSize: 15.sp),
      ),
    ],
  );

  Widget _player() {
    if (!_controller.value.isInitialized) {
      return const VideoSkeleton();
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: GestureDetector(
            onTap: _toggle,
            child: AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  VideoPlayer(_controller),
                  ValueListenableBuilder(
                    valueListenable: _controller,
                    builder: (_, value, _) => AnimatedOpacity(
                      opacity: value.isPlaying ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.play_circle_fill_rounded,
                        size: 72.sp,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(16.w),
          child: VideoProgressIndicator(_controller, allowScrubbing: true),
        ),
      ],
    );
  }
}

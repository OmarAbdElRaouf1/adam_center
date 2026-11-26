import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Network image without a disk cache, so an image replaced on the server
/// under the same URL shows up fresh. [placeholder] is shown while loading
/// and if the image fails; a loaded image fades in over it.
class StoreNetworkImage extends StatelessWidget {
  const StoreNetworkImage({
    super.key,
    required this.url,
    this.placeholder = const StoreImagePlaceholder(),
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String url;
  final Widget placeholder;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) return placeholder;

    return Image.network(
      url,
      fit: fit,
      width: width,
      height: height,
      // Keep the old frame while a carousel page rebuilds instead of
      // blinking back to the placeholder.
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(child: placeholder),
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: StoreMotion.slow,
              curve: Curves.easeOut,
              child: child,
            ),
          ],
        );
      },
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

/// Quiet stand-in for a missing / loading image: a soft tinted surface with
/// a faint emblem-like mark.
class StoreImagePlaceholder extends StatelessWidget {
  const StoreImagePlaceholder({super.key, this.iconSize = 30});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.surfaceAlt, palette.goldSoft],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.diamond_outlined,
        size: iconSize.sp,
        color: palette.gold.withValues(alpha: 0.45),
      ),
    );
  }
}

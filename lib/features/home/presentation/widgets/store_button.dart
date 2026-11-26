import 'package:shimmer/shimmer.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// The store's main call-to-action: a champagne-gold gradient bar with a
/// slow light sheen passing over it. [outlined] gives the quiet secondary
/// version (hairline border, no fill).
class StoreButton extends StatefulWidget {
  const StoreButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.outlined = false,
    this.icon,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool outlined;
  final IconData? icon;
  final double height;

  @override
  State<StoreButton> createState() => _StoreButtonState();
}

class _StoreButtonState extends State<StoreButton>
    with SingleTickerProviderStateMixin {
  late final _sheen = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.outlined) _sheen.repeat();
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = widget.onPressed != null && !widget.isLoading;
    final radius = BorderRadius.circular(18.r);
    final foreground = widget.outlined ? palette.ink : palette.onGold;

    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              color: foreground,
            ),
          ),
        ),
        if (widget.icon != null) ...[
          SizedBox(width: 10.w),
          Icon(widget.icon, size: 21.sp, color: foreground),
        ],
      ],
    );

    // Loading keeps the label in place and runs a shimmer through it
    // instead of swapping it for a spinner.
    final content = AnimatedSwitcher(
      duration: StoreMotion.fast,
      child: widget.isLoading
          ? Shimmer.fromColors(
              key: const ValueKey('loading'),
              period: const Duration(milliseconds: 1100),
              baseColor: foreground.withValues(alpha: 0.35),
              highlightColor: foreground,
              child: label,
            )
          : KeyedSubtree(key: const ValueKey('label'), child: label),
    );

    final Widget surface;
    if (widget.outlined) {
      surface = Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: radius,
          border: Border.all(color: palette.border, width: 1.2),
        ),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: content,
      );
    } else {
      surface = Container(
        decoration: BoxDecoration(
          gradient: palette.goldGradient,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: palette.gold.withValues(alpha: enabled ? 0.35 : 0),
              blurRadius: 22.r,
              offset: Offset(0, 10.h),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Light sheen gliding across the gold.
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _sheen,
                  builder: (context, _) => FractionallySizedBox(
                    widthFactor: 0.35,
                    alignment: Alignment(-2.2 + _sheen.value * 4.4, 0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0),
                            Colors.white.withValues(alpha: 0.16),
                            Colors.white.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: content,
              ),
            ],
          ),
        ),
      );
    }

    return Pressable(
      onTap: enabled ? widget.onPressed : null,
      haptic: true,
      child: AnimatedOpacity(
        duration: StoreMotion.fast,
        opacity: widget.onPressed == null ? 0.5 : 1,
        child: SizedBox(
          width: double.infinity,
          height: widget.height.h,
          child: surface,
        ),
      ),
    );
  }
}

/// Round icon button on a frosted surface (headers, image overlays).
class StoreIconButton extends StatelessWidget {
  const StoreIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badge = 0,
    this.size = 46,
    this.iconSize = 22,
    this.color,
    this.background,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final int badge;
  final double size;
  final double iconSize;
  final Color? color;
  final Color? background;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final button = Pressable(
      onTap: onTap,
      scale: 0.9,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size.w,
            height: size.w,
            decoration: BoxDecoration(
              color: background ?? palette.surface,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border.withValues(alpha: 0.8)),
              boxShadow: [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 14.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Icon(icon, size: iconSize.sp, color: color ?? palette.ink),
          ),
          PositionedDirectional(
            top: -3.h,
            end: -3.w,
            child: CountBadge(count: badge),
          ),
        ],
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

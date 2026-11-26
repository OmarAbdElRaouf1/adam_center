import 'package:flutter/services.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/theme/store_theme.dart';

export 'package:the_one_test/features/home/presentation/theme/store_theme.dart';

/// Shared motion values so every animation in the app feels the same.
abstract class StoreMotion {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 560);
  static const curve = Curves.easeOutCubic;
  static const spring = Curves.easeOutBack;
}

/// Fades [child] in while sliding it up a little, the first time it is
/// built. [index] staggers items of a list (each one starts a beat after
/// the previous; long lists stop adding delay after a few items).
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 28,
    this.axis = Axis.vertical,
    this.duration = StoreMotion.slow,
  });

  final Widget child;
  final int index;
  final double offset;
  final Axis axis;
  final Duration duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: StoreMotion.curve,
  );

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: 70 * widget.index.clamp(0, 7));
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = _curve.value;
        final shift = (1 - t) * widget.offset;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: widget.axis == Axis.vertical
                ? Offset(0, shift)
                : Offset(context.isArabic ? -shift : shift, 0),
            child: child,
          ),
        );
      },
    );
  }
}

/// Shrinks [child] slightly while it is pressed and springs it back on
/// release — the tactile feel used by cards and buttons across the app.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
    this.haptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: enabled ? () => _set(false) : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: _down ? const Duration(milliseconds: 90) : StoreMotion.medium,
        curve: _down ? Curves.easeOut : StoreMotion.spring,
        child: widget.child,
      ),
    );
  }
}

/// Pill page indicator: the active dot stretches into a gold bar.
class StoreDots extends StatelessWidget {
  const StoreDots({
    super.key,
    required this.count,
    required this.current,
    this.activeColor,
    this.inactiveColor,
  });

  final int count;
  final int current;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final active = index == current;
        return AnimatedContainer(
          duration: StoreMotion.medium,
          curve: StoreMotion.curve,
          margin: EdgeInsets.symmetric(horizontal: 3.w),
          width: active ? 22.w : 6.w,
          height: 6.w,
          decoration: BoxDecoration(
            color: active
                ? activeColor ?? palette.gold
                : inactiveColor ?? palette.ink.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(6.w),
          ),
        );
      }),
    );
  }
}

/// Small round count badge that pops whenever [count] changes; hidden at 0.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, this.size = 18});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedSwitcher(
      duration: StoreMotion.medium,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: StoreMotion.spring),
        child: child,
      ),
      child: count <= 0
          ? const SizedBox.shrink(key: ValueKey(0))
          : Container(
              key: ValueKey(count),
              constraints: BoxConstraints(minWidth: size.w, minHeight: size.w),
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              decoration: BoxDecoration(
                color: palette.danger,
                borderRadius: BorderRadius.circular(size.w),
                border: Border.all(color: palette.surface, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                context.localizeDigits(count > 99 ? '99+' : '$count'),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: (size * 0.58).sp,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
    );
  }
}

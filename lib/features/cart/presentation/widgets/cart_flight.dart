import 'dart:math' as math;

import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_network_image.dart';

/// Goes up each time a product lands on a cart icon, so the icons bounce.
final cartLanded = ValueNotifier(0);

final _targets = <_CartFlightTargetState>{};

/// Marks a cart icon as somewhere added products fly to, and bounces it
/// when one lands. With several on screen, the one on the visible page with
/// the highest [priority] wins (the home dock's button over the header's).
class CartFlightTarget extends StatefulWidget {
  const CartFlightTarget({super.key, required this.child, this.priority = 0});

  final Widget child;
  final int priority;

  @override
  State<CartFlightTarget> createState() => _CartFlightTargetState();
}

class _CartFlightTargetState extends State<CartFlightTarget>
    with SingleTickerProviderStateMixin {
  late final _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  void _onLanded() => _bounce.forward(from: 0);

  @override
  void initState() {
    super.initState();
    _targets.add(this);
    cartLanded.addListener(_onLanded);
  }

  @override
  void dispose() {
    _targets.remove(this);
    cartLanded.removeListener(_onLanded);
    _bounce.dispose();
    super.dispose();
  }

  /// Where the icon's centre is, or null when it isn't on the visible page.
  Offset? get _center {
    if (!mounted || ModalRoute.of(context)?.isCurrent == false) return null;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounce,
      // a quick squash-and-pop: up to 1.25 and back with a small overshoot
      builder: (context, child) => Transform.scale(
        scale: 1 + 0.25 * math.sin(_bounce.value * math.pi),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Flies a small round copy of [image] from [from] (the tapped button) to
/// the cart icon on screen. Nothing happens when no cart icon is visible.
void flyToCart(BuildContext from, String image) {
  final fromBox = from.findRenderObject() as RenderBox?;
  if (fromBox == null || !fromBox.attached) return;
  final start = fromBox.localToGlobal(fromBox.size.center(Offset.zero));

  _CartFlightTargetState? best;
  Offset? end;
  for (final target in _targets) {
    final center = target._center;
    if (center == null) continue;
    if (best == null || target.widget.priority > best.widget.priority) {
      best = target;
      end = center;
    }
  }
  if (end == null) return;

  final overlay = Overlay.of(from, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _CartFlight(
      start: start,
      end: end!,
      image: image,
      onLanded: () {
        entry.remove();
        cartLanded.value++;
      },
    ),
  );
  overlay.insert(entry);
}

class _CartFlight extends StatefulWidget {
  const _CartFlight({
    required this.start,
    required this.end,
    required this.image,
    required this.onLanded,
  });

  final Offset start;
  final Offset end;
  final String image;
  final VoidCallback onLanded;

  @override
  State<_CartFlight> createState() => _CartFlightState();
}

class _CartFlightState extends State<_CartFlight>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )..forward().whenComplete(widget.onLanded);

  late final _t = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutCubic,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// A point on a curve from start to end that first rises a little.
  Offset _at(double t) {
    final start = widget.start;
    final end = widget.end;
    final control = Offset(
      (start.dx + end.dx) / 2,
      math.min(start.dy, end.dy) - 110.h,
    );
    final u = 1 - t;
    return start * (u * u) + control * (2 * u * t) + end * (t * t);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, child) {
          final t = _t.value;
          // pops up a bit at the start, then shrinks into the icon
          final size = (t < 0.15 ? 46 + 70 * t : 56.5 - 36 * t).w;
          final center = _at(t);
          return Stack(
            children: [
              Positioned(
                left: center.dx - size / 2,
                top: center.dy - size / 2,
                width: size,
                height: size,
                child: Opacity(
                  opacity: t > 0.9 ? (1 - t) * 10 : 1,
                  child: child,
                ),
              ),
            ],
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: palette.surface,
            border: Border.all(color: palette.goldLight, width: 2),
            boxShadow: [BoxShadow(color: palette.shadow, blurRadius: 12)],
          ),
          child: ClipOval(
            child: StoreNetworkImage(
              url: widget.image,
              placeholder: const StoreImagePlaceholder(iconSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gives [child] a short side-to-side shake whenever [trigger] changes
/// (and once when it first appears, if [onMount]).
class Wiggle extends StatefulWidget {
  const Wiggle({
    super.key,
    required this.child,
    required this.trigger,
    this.onMount = false,
  });

  final Widget child;
  final Object trigger;
  final bool onMount;

  @override
  State<Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<Wiggle> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: StoreMotion.medium,
  );

  @override
  void initState() {
    super.initState();
    if (widget.onMount) _controller.forward();
  }

  @override
  void didUpdateWidget(Wiggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        // three swings that die out
        final angle = 0.06 * math.sin(t * math.pi * 6) * (1 - t);
        return Transform.rotate(angle: angle, child: child);
      },
      child: widget.child,
    );
  }
}

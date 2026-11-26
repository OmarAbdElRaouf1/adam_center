import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Shared chrome of the auth screens: a deep ink hero (with slowly drifting
/// gold glows) holding [header], and the [formCard] rising over its curved
/// bottom edge.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.header, required this.formCard});

  final Widget header;
  final Widget formCard;

  @override
  Widget build(BuildContext context) {
    final heroHeight = MediaQuery.paddingOf(context).top + 400.h;

    return Scaffold(
      key: ValueKey(context.locale.languageCode),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: heroHeight,
                child: const _AuthHero(),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  // Capped so the card doesn't stretch edge to edge on
                  // tablets / landscape.
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      children: [
                        header,
                        Gap(30.h),
                        Reveal(index: 2, offset: 60, child: formCard),
                        Gap(28.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthHero extends StatefulWidget {
  const _AuthHero();

  @override
  State<_AuthHero> createState() => _AuthHeroState();
}

class _AuthHeroState extends State<_AuthHero>
    with SingleTickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat();

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(44.r)),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: palette.nightGradient),
        child: AnimatedBuilder(
          animation: _drift,
          builder: (context, _) {
            final t = _drift.value * 2 * math.pi;
            Widget glow(double x, double y, double size, double alpha) => Align(
              alignment: Alignment(x, y),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.goldLight.withValues(alpha: alpha),
                      palette.goldLight.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            );
            return Stack(
              children: [
                glow(
                  -0.9 + 0.25 * math.sin(t),
                  -0.7 + 0.2 * math.cos(t),
                  320.w,
                  0.28,
                ),
                glow(
                  1 + 0.2 * math.cos(t),
                  0.4 + 0.25 * math.sin(t),
                  280.w,
                  0.2,
                ),
                glow(0.1 * math.sin(2 * t), 1.2, 240.w, 0.12),
              ],
            );
          },
        ),
      ),
    );
  }
}

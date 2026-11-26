import 'package:the_one_test/core/bloc/theme_bloc/theme_bloc.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Glass button on the auth hero that cycles light → dark → auto.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  static const _order = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        final mode = state.themeMode;
        final next = _order[(_order.indexOf(mode) + 1) % _order.length];
        final icon = switch (mode) {
          ThemeMode.light => Icons.light_mode_rounded,
          ThemeMode.dark => Icons.dark_mode_rounded,
          ThemeMode.system => Icons.brightness_auto_rounded,
        };

        return Pressable(
          onTap: () => context.read<ThemeBloc>().add(ThemeChanged(next)),
          scale: 0.88,
          child: Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: AnimatedSwitcher(
              duration: StoreMotion.medium,
              transitionBuilder: (child, animation) => RotationTransition(
                turns: Tween(begin: 0.6, end: 1.0).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                icon,
                key: ValueKey(mode),
                color: context.palette.goldLight,
                size: 19.sp,
              ),
            ),
          ),
        );
      },
    );
  }
}

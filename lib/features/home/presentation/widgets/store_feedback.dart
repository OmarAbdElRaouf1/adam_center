import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Empty / info state: an icon in softly pulsing gold rings, a title, a
/// line of text and an optional action.
class StoreEmptyState extends StatefulWidget {
  const StoreEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<StoreEmptyState> createState() => _StoreEmptyStateState();
}

class _StoreEmptyStateState extends State<StoreEmptyState>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final size = 150.w;

    return Padding(
      padding: EdgeInsets.fromLTRB(32.w, 48.h, 32.w, 24.h),
      child: Column(
        children: [
          Reveal(
            child: SizedBox.square(
              dimension: size,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) => Stack(
                  alignment: Alignment.center,
                  children: [
                    for (final phase in [0.0, 0.5])
                      Builder(
                        builder: (_) {
                          final t = (_pulse.value + phase) % 1;
                          return Container(
                            width: size * (0.55 + 0.45 * t),
                            height: size * (0.55 + 0.45 * t),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: palette.gold.withValues(
                                  alpha: 0.35 * (1 - t),
                                ),
                                width: 1.5,
                              ),
                            ),
                          );
                        },
                      ),
                    child!,
                  ],
                ),
                child: Container(
                  width: size * 0.55,
                  height: size * 0.55,
                  decoration: BoxDecoration(
                    color: palette.goldSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, size: 38.sp, color: palette.gold),
                ),
              ),
            ),
          ),
          Gap(20.h),
          Reveal(
            index: 1,
            child: Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w800,
                color: palette.ink,
              ),
            ),
          ),
          if (widget.message != null) ...[
            Gap(10.h),
            Reveal(
              index: 2,
              child: Text(
                widget.message!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5.sp,
                  height: 1.6,
                  color: palette.muted,
                ),
              ),
            ),
          ],
          if (widget.actionLabel != null) ...[
            Gap(26.h),
            Reveal(
              index: 3,
              child: FractionallySizedBox(
                widthFactor: 0.8,
                child: StoreButton(
                  label: widget.actionLabel!,
                  onPressed: widget.onAction,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Error state in the store style: a soft icon, the server message and a
/// retry button. Takes the same arguments as the core FailureWidget.
class StoreFailure extends StatelessWidget {
  const StoreFailure({
    super.key,
    this.state,
    required this.errorMessage,
    required this.onRetry,
  });

  final BaseState? state;
  final String errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: StoreEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Something went wrong'.tr(),
        message: errorMessage.isEmpty ? null : errorMessage,
        actionLabel: 'Retry'.tr(),
        onAction: onRetry,
      ),
    );
  }
}

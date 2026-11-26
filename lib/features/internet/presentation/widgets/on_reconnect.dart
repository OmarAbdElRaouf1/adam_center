import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/internet_cubit.dart';

/// Calls [onReconnect] each time the connection comes back after being lost,
/// so the screen under [child] can reload its data by itself.
///
/// It waits [delay] first: the network is reported up a moment before
/// requests actually go through.
class OnReconnect extends StatelessWidget {
  const OnReconnect({
    super.key,
    required this.onReconnect,
    required this.child,
    this.delay = const Duration(seconds: 1),
  });

  final VoidCallback onReconnect;
  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return BlocListener<InternetCubit, InternetState>(
      listenWhen: (previous, current) =>
          previous is InternetOffState && current is InternetOnState,
      listener: (context, _) => Future.delayed(delay, () {
        if (context.mounted) onReconnect();
      }),
      child: child,
    );
  }
}

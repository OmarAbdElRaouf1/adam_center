import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

import '../cubit/internet_cubit.dart';

/// Covers the app with the no-internet screen while the device is offline.
///
/// The app ([child], the navigator) stays mounted underneath — only hidden
/// and made untouchable — so once the connection is back the user is on the
/// exact screen they left, with its scroll position and input intact.
class NoInternetOverlay extends StatelessWidget {
  const NoInternetOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InternetCubit(),
      child: BlocConsumer<InternetCubit, InternetState>(
        listenWhen: (_, state) => state is InternetOffState,
        // drop the keyboard of a hidden text field
        listener: (_, _) => FocusManager.instance.primaryFocus?.unfocus(),
        builder: (context, state) {
          final offline = state is InternetOffState;
          return Stack(
            children: [
              IgnorePointer(
                ignoring: offline,
                child: ExcludeSemantics(excluding: offline, child: child),
              ),
              if (offline) const Positioned.fill(child: _NoInternetView()),
            ],
          );
        },
      ),
    );
  }
}

class _NoInternetView extends StatelessWidget {
  const _NoInternetView();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.background,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Reveal(
              child: Lottie.asset(
                'assets/lottie/no_internet.json',
                height: 230.h,
              ),
            ),
            SizedBox(height: 18.h),
            Reveal(
              index: 1,
              child: Text(
                'noInternet'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: palette.ink,
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Reveal(
              index: 2,
              child: Text(
                'We will take you back to where you were once you are online'
                    .tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  height: 1.6,
                  color: palette.muted,
                ),
              ),
            ),
            SizedBox(height: 26.h),
            Reveal(
              index: 3,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: palette.goldSoft,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 14.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: palette.gold,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      'Waiting for connection'.tr(),
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: palette.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_header.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_logo.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Home's frosted top bar: menu, emblem, cart, then a greeting line and a
/// search pill with the barcode scanner.
class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key, this.onSearchTap, this.onScanTap});

  final VoidCallback? onSearchTap;
  final VoidCallback? onScanTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            18.w,
            MediaQuery.paddingOf(context).top + 8.h,
            18.w,
            14.h,
          ),
          decoration: BoxDecoration(
            color: palette.background.withValues(alpha: 0.82),
            border: Border(
              bottom: BorderSide(
                color: palette.border.withValues(alpha: 0.6),
                width: 0.8,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 52.h,
                child: Row(
                  children: [
                    StoreIconButton(
                      icon: Icons.notes_rounded,
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        Scaffold.of(context).openDrawer();
                      },
                    ),
                    const Spacer(),
                    Hero(
                      tag: 'store-logo',
                      child: StoreLogo(size: 48.h),
                    ),
                    const Spacer(),
                    const StoreHeaderCartAction(),
                  ],
                ),
              ),
              Gap(14.h),
              _SearchPill(onTap: onSearchTap, onScanTap: onScanTap),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({this.onTap, this.onScanTap});

  final VoidCallback? onTap;
  final VoidCallback? onScanTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        height: 52.h,
        padding: EdgeInsetsDirectional.only(start: 18.w, end: 6.w),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: palette.shadow,
              blurRadius: 18.r,
              offset: Offset(0, 6.h),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, color: palette.gold, size: 22.sp),
            Gap(12.w),
            Expanded(
              child: Text(
                'Search for products'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.5.sp, color: palette.subtle),
              ),
            ),
            Pressable(
              onTap: onScanTap,
              scale: 0.88,
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: palette.goldSoft,
                  borderRadius: BorderRadius.circular(13.r),
                ),
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 20.sp,
                  color: palette.gold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

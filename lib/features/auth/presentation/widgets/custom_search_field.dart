import 'package:easy_localization/easy_localization.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/home/presentation/theme/store_theme.dart';

class CustomSearchField extends StatelessWidget {
  const CustomSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.onClear,
    this.fillColor,
    this.suffix,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final Color? fillColor;

  /// Shown at the end of the field while it is empty.
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18.r),
      borderSide: BorderSide(color: color, width: width),
    );

    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      cursorColor: palette.gold,
      style: TextStyle(fontSize: 15.sp, color: palette.ink),
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search for products'.tr(),
        hintStyle: TextStyle(color: palette.subtle, fontSize: 14.5.sp),
        prefixIconConstraints: BoxConstraints(minWidth: 50.w, minHeight: 24.sp),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: palette.gold,
          size: 22.sp,
        ),
        suffixIconConstraints: BoxConstraints(minWidth: 48.w, minHeight: 24.sp),
        suffixIcon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: controller?.text.isNotEmpty == true
              ? IconButton(
                  key: const ValueKey('clear'),
                  icon: Icon(Icons.close_rounded, size: 18.sp),
                  padding: EdgeInsets.zero,
                  onPressed: onClear,
                  style: IconButton.styleFrom(
                    foregroundColor: palette.ink,
                    backgroundColor: palette.surfaceAlt,
                    minimumSize: Size(32.w, 32.w),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
              : KeyedSubtree(
                  key: const ValueKey('suffix'),
                  child: suffix ?? const SizedBox.shrink(),
                ),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 16.h),
        border: border(palette.border, 1),
        enabledBorder: border(palette.border, 1),
        focusedBorder: border(palette.gold, 1.6),
        filled: true,
        fillColor: fillColor ?? palette.surface,
      ),
    );
  }
}

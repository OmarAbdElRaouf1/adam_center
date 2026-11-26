import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/custom_snack_bar.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';
import 'package:the_one_test/features/product_details/data/models/product_reviews_model.dart';
import 'package:the_one_test/features/product_details/presentation/manager/product_reviews_cubit/product_reviews_cubit.dart';
import 'package:the_one_test/features/product_details/presentation/widgets/product_rating_stars.dart';

/// Opens the sheet where the customer picks 1–5 stars and writes a comment.
void showWriteReviewSheet(BuildContext context) {
  final cubit = context.read<ProductReviewsCubit>();
  if (!cubit.canReview) {
    showCustomSnackBar(
      context,
      'Please sign in to rate this product'.tr(),
      icon: Icons.info_outline,
      iconColor: Colors.amber,
    );
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.palette.background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
    ),
    builder: (_) => BlocProvider.value(value: cubit, child: const _Sheet()),
  );
}

class _Sheet extends StatefulWidget {
  const _Sheet();

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  final _comment = TextEditingController();
  int _rating = 0;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      showCustomSnackBar(
        context,
        'Please choose a rating'.tr(),
        icon: Icons.info_outline,
        iconColor: Colors.amber,
      );
      return;
    }
    final saved = await context.read<ProductReviewsCubit>().submit(
      rating: _rating,
      comment: _comment.text,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
      showCustomSnackBar(context, 'Thanks for your review'.tr());
    } else {
      showCustomSnackBar(
        context,
        'Could not send your review, try again'.tr(),
        icon: Icons.error_outline,
        iconColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        20.h,
        20.w,
        MediaQuery.viewInsetsOf(context).bottom + 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StoreSectionLabel('Your rating'.tr()),
          Gap(16.h),
          Center(
            child: RatingBar.builder(
              itemCount: 5,
              minRating: 1,
              itemSize: 40.sp,
              glow: false,
              itemPadding: EdgeInsets.symmetric(horizontal: 4.w),
              unratedColor: palette.border,
              itemBuilder: (_, _) =>
                  const Icon(Icons.star_rounded, color: productStarColor),
              onRatingUpdate: (value) => _rating = value.round(),
            ),
          ),
          Gap(18.h),
          TextField(
            controller: _comment,
            maxLines: 4,
            minLines: 3,
            style: TextStyle(fontSize: 14.sp, color: palette.ink),
            decoration: InputDecoration(
              hintText: 'Share your opinion about the product (optional)'.tr(),
              hintStyle: TextStyle(fontSize: 13.5.sp, color: palette.subtle),
              filled: true,
              fillColor: palette.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(color: palette.border),
              ),
            ),
          ),
          Gap(18.h),
          BlocBuilder<ProductReviewsCubit, BaseState<ProductReviewsModel>>(
            builder: (context, state) => StoreButton(
              label: 'Submit review'.tr(),
              icon: Icons.send_rounded,
              isLoading: state.metadata['submitting'] == true,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/shimmer_skeletons.dart';
import 'package:the_one_test/features/category_products/data/models/category_model.dart';
import 'package:the_one_test/features/category_products/presentation/manager/category_bloc/category_bloc.dart';
import 'package:the_one_test/features/category_products/presentation/manager/category_selection_cubit/category_selection_cubit.dart';
import 'package:the_one_test/features/home/presentation/widgets/home_bottom_nav_bar.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_network_image.dart';

/// Home's main categories: tall photo tiles with the name on a dark fade
/// at the bottom, sliding in one after another.
class ParentCategoryPreviewList extends StatelessWidget {
  const ParentCategoryPreviewList({super.key});

  @override
  Widget build(BuildContext context) {
    final width = (context.screenWidth * 0.36).clamp(120.0, 200.0);
    final height = width * 1.3;

    return BlocBuilder<CategoryBloc, BaseState<ParentCategoryModel>>(
      builder: (context, state) {
        final parents = state.items;

        if (state.isLoading) {
          return SizedBox(
            height: height,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              itemCount: 4,
              separatorBuilder: (_, _) => Gap(14.w),
              itemBuilder: (_, _) => BlockShimmer(
                width: width,
                height: height,
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
          );
        }

        if (parents.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: height + 16.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
            itemCount: parents.length,
            separatorBuilder: (_, _) => Gap(14.w),
            itemBuilder: (context, index) {
              final category = parents[index];
              return Reveal(
                index: index,
                axis: Axis.horizontal,
                child: _CategoryTile(
                  title: category.title,
                  image: category.image,
                  width: width,
                  onTap: () {
                    getIt<CategorySelectionCubit>().select(category.id);
                    openStoreTab(context, HomeTab.categories);
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.title,
    required this.image,
    required this.width,
    required this.onTap,
  });

  final String title;
  final String image;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Pressable(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: palette.shadow,
              blurRadius: 18.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              StoreNetworkImage(url: image),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [
                      Colors.black.withValues(alpha: 0.72),
                      Colors.black.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 14.w,
                end: 14.w,
                bottom: 14.h,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                    ),
                    Container(
                      width: 26.w,
                      height: 26.w,
                      decoration: BoxDecoration(
                        gradient: palette.accentGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 15.sp,
                        color: palette.onAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

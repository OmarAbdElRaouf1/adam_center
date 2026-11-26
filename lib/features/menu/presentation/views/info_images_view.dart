import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/shimmer_skeletons.dart';
import 'package:the_one_test/features/menu/data/models/info_image_model.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';
import 'package:the_one_test/features/menu/presentation/manager/info_images_cubit/info_images_cubit.dart';
import 'package:the_one_test/features/internet/presentation/widgets/on_reconnect.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_network_image.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_feedback.dart';

class InfoImagesView extends StatelessWidget {
  const InfoImagesView({super.key, required this.title, required this.fetcher});

  final String title;
  final InfoImagesFetcher fetcher;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Not resolved via getIt: `fetcher` is a per-call closure supplied by
      // the caller, not a getIt-managed dependency — there's nothing for DI
      // to wire together here.
      create: (_) => InfoImagesCubit(fetcher)..fetch(),
      child: Builder(
        builder: (context) => OnReconnect(
          onReconnect: () {
            final cubit = context.read<InfoImagesCubit>();
            if (cubit.state.isFailure) cubit.fetch();
          },
          child: StorePage(
            title: title,
            child: BlocBuilder<InfoImagesCubit, BaseState<InfoImageModel>>(
              builder: (context, state) {
                if (state.isLoading || state.isInitial) {
                  return ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 16.h),
                    children: List.generate(
                      3,
                      (_) => BlockShimmer(
                        height: 180.h,
                        margin: EdgeInsets.only(bottom: 16.h),
                      ),
                    ),
                  );
                }
                if (state.isFailure) {
                  return StoreFailure(
                    state: state,
                    errorMessage:
                        state.errorMessage ?? 'Something went wrong'.tr(),
                    onRetry: () => context.read<InfoImagesCubit>().fetch(),
                  );
                }
                if (state.items.isEmpty) {
                  return Center(child: Text('No data available'.tr()));
                }
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 100.h),
                  itemCount: state.items.length,
                  separatorBuilder: (_, _) => Gap(16.h),
                  itemBuilder: (context, index) => Reveal(
                    index: index,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24.r),
                      child: Image.network(
                        state.items[index].imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => SizedBox(
                          height: 200.h,
                          child: const StoreImagePlaceholder(),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

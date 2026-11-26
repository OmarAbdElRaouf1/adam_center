import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/empty_state_widget.dart';
import 'package:the_one_test/core/widgets/shimmer_skeletons.dart';
import 'package:the_one_test/features/checkout/data/models/address_model.dart';
import 'package:the_one_test/features/checkout/presentation/manager/choose_address_bloc/choose_address_bloc.dart';
import 'package:the_one_test/features/checkout/presentation/views/add_address_view.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';
import 'package:the_one_test/features/internet/presentation/widgets/on_reconnect.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_feedback.dart';

class ChooseAddressView extends StatelessWidget {
  const ChooseAddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChooseAddressBloc>()..add(const LoadAddresses()),
      child: const _ChooseAddressBody(),
    );
  }
}

class _ChooseAddressBody extends StatelessWidget {
  const _ChooseAddressBody();

  void _selectAddress(BuildContext context, AddressModel address) {
    context.read<ChooseAddressBloc>().add(SelectAddress(address));
  }

  Future<void> _addNewAddress(BuildContext context) async {
    final bloc = context.read<ChooseAddressBloc>();
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddAddressView()),
    );
    if (added == true) {
      bloc.add(const LoadAddresses());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChooseAddressBloc, BaseState<AddressModel>>(
      listenWhen: (previous, current) =>
          current.status == Status.success &&
          current.metadata['action'] == 'select',
      listener: (context, state) => Navigator.pop(context, true),
      child: OnReconnect(
        onReconnect: () {
          final bloc = context.read<ChooseAddressBloc>();
          if (bloc.state.isFailure) bloc.add(const LoadAddresses());
        },
        child: StorePage(
          title: 'Choose Address'.tr(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StoreSectionLabel('Saved Addresses'.tr()),
                Gap(14.h),
                Expanded(
                  child:
                      BlocBuilder<ChooseAddressBloc, BaseState<AddressModel>>(
                        builder: (context, state) {
                          if (state.isLoading || state.isInitial) {
                            return const ListRowShimmer(itemCount: 3);
                          }
                          if (state.isFailure) {
                            return StoreFailure(
                              state: state,
                              errorMessage: state.errorMessage ?? '',
                              onRetry: () => context
                                  .read<ChooseAddressBloc>()
                                  .add(const LoadAddresses()),
                            );
                          }
                          if (state.items.isEmpty) {
                            return SingleChildScrollView(
                              child: StoreEmptyState(
                                icon: Icons.location_off_outlined,
                                title: 'No saved addresses yet'.tr(),
                              ),
                            );
                          }
                          return ListView.separated(
                            itemCount: state.items.length,
                            separatorBuilder: (_, _) => Gap(12.h),
                            itemBuilder: (context, index) {
                              final address = state.items[index];
                              return Reveal(
                                index: index,
                                child: _AddressCard(
                                  address: address,
                                  onTap: () => _selectAddress(context, address),
                                ),
                              );
                            },
                          );
                        },
                      ),
                ),
                Gap(16.h),
                StoreButton(
                  label: 'Add Address'.tr(),
                  icon: Icons.add_location_alt_outlined,
                  outlined: true,
                  onPressed: () => _addNewAddress(context),
                ),
                Gap(60.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address, required this.onTap});

  final AddressModel address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final details = TextStyle(
      fontSize: 13.sp,
      color: palette.muted,
      height: 1.5,
    );

    return StoreCard(
      onTap: onTap,
      padding: EdgeInsets.all(16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              gradient: address.isMain ? palette.goldGradient : null,
              color: address.isMain ? null : palette.goldSoft,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              address.isMain ? Icons.home_rounded : Icons.location_on_outlined,
              color: address.isMain ? palette.onGold : palette.gold,
              size: 21.sp,
            ),
          ),
          Gap(14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        address.districtLabel ?? 'Address'.tr(),
                        style: TextStyle(
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                    ),
                    if (address.isMain) ...[
                      Gap(8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: palette.goldSoft,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'Main Address'.tr(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: palette.gold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Gap(4.h),
                Text(
                  address.arabicName ?? address.englishName ?? '',
                  style: details,
                ),
                Text(address.customerPhone ?? '', style: details),
                Text(
                  address.customerAddress ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: details,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: palette.subtle),
        ],
      ),
    );
  }
}

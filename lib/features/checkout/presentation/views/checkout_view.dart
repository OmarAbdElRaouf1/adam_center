import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart' hide CustomTextFormField;
import 'package:the_one_test/core/widgets/widgets/validators.dart';
import 'package:the_one_test/features/account/presentation/manager/account_cubit/account_cubit.dart';
import 'package:the_one_test/features/auth/data/models/district_model.dart';
import 'package:the_one_test/features/auth/data/models/governorate_model.dart';
import 'package:the_one_test/features/auth/data/models/user_model.dart';
import 'package:the_one_test/features/auth/presentation/widgets/location_dropdowns.dart';
import 'package:the_one_test/features/cart/data/models/cart_model.dart';
import 'package:the_one_test/features/cart/presentation/manager/cart_bloc/cart_bloc.dart';
import 'package:the_one_test/features/checkout/data/models/delivery_info_model.dart';
import 'package:the_one_test/features/checkout/presentation/manager/payment_bloc/payment_bloc.dart';
import 'package:the_one_test/features/checkout/presentation/views/choose_address_view.dart';
import 'package:the_one_test/features/checkout/presentation/widgets/payment_summary.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_button.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_scaffold.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_network_image.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';

/// Single-page checkout: contact details, delivery address, order summary,
/// discount code and totals. Payment is always cash on delivery.
class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key, required this.subtotal});

  final double subtotal;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // The address is only known on submit — it travels with PlaceOrder.
      create: (_) =>
          getIt<PaymentBloc>(param1: subtotal, param2: DeliveryInfoModel.empty),
      child: const _CheckoutBody(),
    );
  }
}

class _CheckoutBody extends StatefulWidget {
  const _CheckoutBody();

  @override
  State<_CheckoutBody> createState() => _CheckoutBodyState();
}

class _CheckoutBodyState extends State<_CheckoutBody> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _block = TextEditingController();
  final _street = TextEditingController();
  final _gada = TextEditingController();
  final _house = TextEditingController();
  final _floor = TextEditingController();
  final _notes = TextEditingController();
  final _apartment = TextEditingController();

  GovernorateModel? _governorate;
  DistrictModel? _district;
  String? _initialGovernorate;
  String? _initialDistrict;

  // Bumped when a saved address is picked so the dropdowns re-initialize.
  int _addressVersion = 0;

  @override
  void initState() {
    super.initState();
    _hydrateFrom(getIt<AccountCubit>().state, includeContact: true);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _email,
      _block,
      _street,
      _gada,
      _house,
      _floor,
      _notes,
      _apartment,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _hydrateFrom(UserModel? user, {bool includeContact = false}) {
    if (user == null) return;
    if (includeContact) {
      _name.text = [
        user.englishName ?? user.arabicName,
        user.lastName,
      ].whereType<String>().where((s) => s.isNotEmpty).join(' ');
      _phone.text = user.customerPhone;
      _email.text = user.email ?? '';
    }
    _block.text = user.block ?? '';
    _street.text = user.streetName ?? '';
    _gada.text = user.gada ?? '';
    _house.text = user.houseNo ?? '';
    _floor.text = user.floor ?? '';
    _apartment.text = user.apartment ?? '';
    _notes.text = user.addressNotes ?? '';
    _initialGovernorate = user.regionName;
    _initialDistrict = user.districtName;
    _governorate = null;
    _district = null;
  }

  Future<void> _pickSavedAddress() async {
    final picked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ChooseAddressView()),
    );
    if (picked == true && mounted) {
      setState(() {
        _hydrateFrom(getIt<AccountCubit>().state);
        _addressVersion++;
      });
    }
  }

  void _submit() {
    final validForm = _formKey.currentState!.validate();
    if (_governorate == null) {
      context.showErrorMessage('Please select governorate'.tr());
      return;
    }
    if (!validForm) return;

    context.read<PaymentBloc>().add(
      PlaceOrder(
        DeliveryInfoModel(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          governorate: _governorate!.name,
          area: _district?.name ?? '',
          block: _block.text.trim(),
          street: _street.text.trim(),
          gada: _gada.text.trim(),
          house: _house.text.trim(),
          floor: _floor.text.trim(),
          apartment: _apartment.text.trim(),
          notes: _notes.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(
      listenWhen: (previous, current) =>
          current.orderPlaced != previous.orderPlaced ||
          current.orderError != previous.orderError,
      listener: (context, state) {
        if (state.orderPlaced) {
          context.showSuccessMessage('Order placed'.tr());
          getIt<CartBloc>().add(const FetchCartItems());
          popToStoreRoot(context);
          return;
        }
        if (state.orderError != null) {
          context.showErrorMessage(state.orderError!);
        }
      },
      builder: (context, state) {
        return StorePage(
          key: ValueKey(context.locale.languageCode),
          title: 'Complete Order'.tr(),
          bottomBar: _BottomBar(
            child: StoreButton(
              icon: Icons.check_circle_outline_rounded,
              label: 'Finish Order'.tr(),
              isLoading: state.isPlacingOrder,
              onPressed: _submit,
            ),
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 60.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _PaymentMethodNote(),
                  Gap(16.h),
                  Reveal(child: StoreCard(child: _contactSection())),
                  Gap(16.h),
                  Reveal(index: 1, child: StoreCard(child: _addressSection())),
                  Gap(16.h),
                  Reveal(
                    index: 2,
                    child: StoreCard(child: _summarySection(state)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _contactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _SectionTitle('Contact Information'.tr(), step: 1)),
            Pressable(
              onTap: _pickSavedAddress,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: context.palette.goldSoft,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bookmark_outline_rounded,
                      size: 15.sp,
                      color: context.palette.gold,
                    ),
                    Gap(4.w),
                    Text(
                      'My Addresses'.tr(),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: context.palette.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Gap(18.h),
        _CheckoutField(
          hint: 'Name'.tr(),
          required: true,
          controller: _name,
          validator: Validators.validateEmpty,
        ),
        Gap(14.h),
        _CheckoutField(
          hint: 'Mobile Number'.tr(),
          required: true,
          controller: _phone,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(11),
          ],
          validator: Validators.phoneNumberValidator,
          trailing: const _CountryCode(),
        ),
        Gap(14.h),
        _CheckoutField(
          hint: 'Email'.tr(),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          validator: (value) => (value ?? '').trim().isEmpty
              ? null
              : Validators.emailValidator(value),
        ),
      ],
    );
  }

  Widget _addressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle('Address'.tr(), step: 2),
        Gap(18.h),
        _FieldLabel('Country'.tr(), required: true),
        Gap(10.h),
        _CheckoutField(hint: 'Egypt'.tr(), value: 'Egypt'.tr(), readOnly: true),
        Gap(22.h),
        LocationDropdowns(
          key: ValueKey(_addressVersion),
          initialGovernorateName: _initialGovernorate,
          initialDistrictName: _initialDistrict,
          governorateLabel: _FieldLabel('Governorate'.tr(), required: true),
          districtLabel: _FieldLabel('Area'.tr()),
          onSelectionChanged: (governorate, district) {
            _governorate = governorate;
            _district = district;
          },
        ),
        Gap(22.h),
        _CheckoutField(
          hint: 'Block'.tr(),
          required: true,
          controller: _block,
          validator: Validators.validateEmpty,
        ),
        Gap(14.h),
        _CheckoutField(
          hint: 'Street'.tr(),
          required: true,
          controller: _street,
          validator: Validators.validateEmpty,
        ),
        Gap(14.h),
        _CheckoutField(hint: 'Gada'.tr(), controller: _gada),
        Gap(14.h),
        _CheckoutField(
          hint: 'House'.tr(),
          required: true,
          controller: _house,
          validator: Validators.validateEmpty,
        ),
        Gap(14.h),
        _CheckoutField(hint: 'Floor'.tr(), controller: _floor),
        Gap(14.h),
        _CheckoutField(hint: 'Delivery Notes'.tr(), controller: _notes),
        Gap(14.h),
        _CheckoutField(hint: 'Apartment'.tr(), controller: _apartment),
      ],
    );
  }

  Widget _summarySection(PaymentState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle('Order Summary'.tr(), step: 3),
        Gap(18.h),
        BlocBuilder<CartBloc, BaseState<CartItemModel>>(
          bloc: getIt<CartBloc>(),
          builder: (context, cart) => Column(
            children: [
              for (final item in cart.items) ...[
                _SummaryItem(item: item),
                Gap(14.h),
              ],
            ],
          ),
        ),
        Gap(10.h),
        PaymentSummary(
          subtotal: state.subtotal,
          deliveryFee: state.deliveryFee,
          total: state.total,
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.step});

  final String text;
  final int step;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Container(
          width: 28.w,
          height: 28.w,
          decoration: BoxDecoration(
            gradient: palette.accentGradient,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            context.localizeDigits('$step'),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w800,
              color: palette.onAccent,
            ),
          ),
        ),
        Gap(10.w),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: palette.ink,
            ),
          ),
        ),
      ],
    );
  }
}

/// "Cash on delivery" — the only payment method.
class _PaymentMethodNote extends StatelessWidget {
  const _PaymentMethodNote();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        gradient: palette.nightGradient,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Row(
        children: [
          Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              gradient: palette.accentGradient,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.payments_outlined,
              color: palette.onAccent,
              size: 21.sp,
            ),
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cash on Delivery'.tr(),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Pay when your order arrives'.tr(),
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.verified_rounded, color: palette.goldLight, size: 22.sp),
        ],
      ),
    );
  }
}

/// Field caption with a red required mark.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: context.palette.muted,
        ),
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyle(color: context.palette.danger),
            ),
        ],
      ),
    );
  }
}

/// White outlined field whose placeholder carries the required mark.
class _CheckoutField extends StatelessWidget {
  const _CheckoutField({
    required this.hint,
    this.controller,
    this.value,
    this.required = false,
    this.readOnly = false,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.trailing,
  });

  final String hint;
  final TextEditingController? controller;

  /// Fixed text for read-only fields.
  final String? value;
  final bool required;
  final bool readOnly;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextFormField(
      controller: controller,
      initialValue: controller == null ? value : null,
      readOnly: readOnly,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: TextStyle(fontSize: 15.sp, color: context.palette.ink),
      decoration: InputDecoration(
        hint: Text.rich(
          TextSpan(
            text: hint,
            style: TextStyle(fontSize: 15.sp, color: palette.subtle),
            children: [
              if (required)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: context.palette.danger),
                ),
            ],
          ),
        ),
        filled: true,
        fillColor: readOnly ? palette.surfaceAlt : palette.background,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 17.h),
        suffixIcon: trailing,
        border: border(palette.border),
        enabledBorder: border(palette.border),
        focusedBorder: border(palette.gold, 1.6),
        errorBorder: border(palette.danger),
        focusedErrorBorder: border(palette.danger, 1.6),
      ),
    );
  }
}

/// "🇪🇬 EG +20" box at the end of the phone field.
class _CountryCode extends StatelessWidget {
  const _CountryCode();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96.w,
      margin: EdgeInsets.all(1.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.palette.surfaceAlt,
        borderRadius: BorderRadiusDirectional.horizontal(
          end: Radius.circular(15.r),
        ),
      ),
      child: Text(
        '🇪🇬  EG +20',
        textDirection: TextDirection.ltr,
        style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.item});

  final CartItemModel item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: SizedBox.square(
                dimension: 58.w,
                child: StoreNetworkImage(url: item.productImage),
              ),
            ),
            PositionedDirectional(
              top: -6.h,
              end: -6.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: palette.cta,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  context.localizeDigits('×${item.salesQuantity}'),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: palette.onCta,
                  ),
                ),
              ),
            ),
          ],
        ),
        Gap(14.w),
        Expanded(
          child: Text(
            context.localizeDigits(item.productName),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: palette.ink,
            ),
          ),
        ),
        Gap(12.w),
        Text(
          context.localizeDigits(
            '${item.total.toStringAsFixed(0)} ${'EGP'.tr()}',
          ),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w800,
            color: palette.ink,
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        border: Border(
          top: BorderSide(color: context.palette.border.withValues(alpha: 0.7)),
        ),
        boxShadow: [
          BoxShadow(
            color: context.palette.shadow,
            blurRadius: 30.r,
            offset: Offset(0, -8.h),
          ),
        ],
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

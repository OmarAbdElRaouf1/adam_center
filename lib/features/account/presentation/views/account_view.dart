import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/account/presentation/manager/account_cubit/account_cubit.dart';
import 'package:the_one_test/features/account/presentation/widgets/account_header.dart';
import 'package:the_one_test/features/account/presentation/widgets/account_info_fields.dart';
import 'package:the_one_test/features/auth/data/models/user_model.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_motion.dart';
import 'package:the_one_test/features/home/presentation/widgets/store_page.dart';

class AccountView extends StatefulWidget {
  const AccountView({super.key});

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  bool _controllersHydrated = false;

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  void _hydrateControllers(UserModel? user) {
    if (_controllersHydrated) return;
    _controllersHydrated = true;
    firstNameController.text = user?.englishName ?? '';
    lastNameController.text = user?.lastName ?? '';
    phoneController.text = user?.customerPhone ?? '';
    emailController.text = user?.email ?? '';
  }

  @override
  Widget build(BuildContext context) {
    // AccountCubit is a shared, app-wide singleton (see AccountServiceLocator)
    // so other screens' address/profile changes reflect here too — passed
    // explicitly via `bloc:` rather than a scoped BlocProvider, so popping
    // this screen never disposes it.
    return BlocBuilder<AccountCubit, UserModel?>(
      bloc: getIt<AccountCubit>(),
      builder: (context, user) {
        _hydrateControllers(user);
        return StorePage(
          key: ValueKey(context.locale.languageCode),
          title: 'My Account'.tr(),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 100.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Reveal(
                  child: AccountHeader(
                    name: [
                      user?.englishName,
                      user?.lastName,
                    ].whereType<String>().where((s) => s.isNotEmpty).join(' '),
                    subtitle: user?.email,
                  ),
                ),
                Gap(28.h),
                StoreSectionLabel('Personal Information'.tr()),
                Gap(14.h),
                AccountInfoFields(
                  firstNameController: firstNameController,
                  lastNameController: lastNameController,
                  phoneController: phoneController,
                  emailController: emailController,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

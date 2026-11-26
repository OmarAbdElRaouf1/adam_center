import 'package:easy_localization/easy_localization.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/features/auth/presentation/manager/signup_bloc/signup_bloc.dart';
import 'package:the_one_test/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:the_one_test/features/auth/presentation/widgets/auth_form_card.dart';
import 'package:the_one_test/features/auth/presentation/widgets/auth_header.dart';
import 'package:the_one_test/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:the_one_test/features/auth/presentation/widgets/lanuage_toggle.dart';
import 'package:the_one_test/features/auth/presentation/widgets/signup_form.dart';
import 'package:the_one_test/features/auth/presentation/widgets/theme_toggle_button.dart';

class SignupView extends StatelessWidget {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      header: AuthHeader(
        title: 'Sign Up'.tr(),
        subtitle: 'Join us and start your journey'.tr(),
        topRow: Padding(
          padding: EdgeInsetsDirectional.only(
            top: 12.h,
            start: 16.w,
            end: 16.w,
          ),
          child: Row(
            children: [
              const AuthBackButton(),
              const Spacer(),
              const ThemeToggleButton(),
              SizedBox(width: 8.w),
              const LanguageToggle(),
            ],
          ),
        ),
      ),
      formCard: AuthFormCard(
        child: BlocProvider(
          create: (context) => getIt<SignupBloc>(),
          child: const SignupForm(),
        ),
      ),
    );
  }
}

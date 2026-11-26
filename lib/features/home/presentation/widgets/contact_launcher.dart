import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:the_one_test/core/helper/helper.dart';
import 'package:the_one_test/core/widgets/custom_snack_bar.dart';
import 'package:the_one_test/features/home/presentation/widgets/contact_number_sheet.dart';

/// The store's contact numbers (local format). WhatsApp and calls ask which
/// one to use when there is more than one.
const List<String> contactPhoneNumbers = ['01040198009', '01040338171'];

/// Local `01…` → international `201…` (what wa.me and tel: expect).
String internationalNumber(String local) =>
    local.startsWith('0') ? '2${local.substring(1)}' : local;

// Store's social pages for the contact menu. While a link is empty its
// button still shows and tells the user the page isn't available yet.
const String instagramUrl = '';
const String tiktokUrl = '';
const String snapchatUrl = '';

Future<void> openExternalUrl(BuildContext context, String url) async {
  if (url.isEmpty) {
    showCustomSnackBar(
      context,
      'Coming soon'.tr(),
      icon: Icons.info_outline,
      iconColor: Colors.white70,
    );
    return;
  }
  var launched = false;
  try {
    launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {}

  if (!launched && context.mounted) {
    showCustomSnackBar(
      context,
      'Unable to open link'.tr(),
      icon: Icons.error_outline,
      iconColor: Colors.redAccent,
    );
  }
}

/// Opens a WhatsApp chat — first asking which number when there are several.
Future<void> openWhatsApp(BuildContext context) async {
  final number = await pickContactNumber(context, whatsApp: true);
  if (number == null || !context.mounted) return;
  var launched = false;
  try {
    launched = await launchUrl(
      Uri.parse('https://wa.me/${internationalNumber(number)}'),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {}

  if (!launched && context.mounted) {
    showCustomSnackBar(
      context,
      'Unable to open WhatsApp'.tr(),
      icon: Icons.error_outline,
      iconColor: Colors.redAccent,
    );
  }
}

/// Calls the store — first asking which number when there are several.
Future<void> callContactPhone(BuildContext context) async {
  final number = await pickContactNumber(context);
  if (number != null) await callNumber(number);
}

Future<void> callNumber(String number) async {
  try {
    await launchUrl(Uri.parse('tel:+${internationalNumber(number)}'));
  } catch (_) {}
}

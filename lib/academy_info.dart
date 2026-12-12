import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Academy contact details (from the original website).
const kWhatsAppDigits = '919234695027';
const kWhatsAppDisplay = '+919234695027';
const kInstagram = 'aziziquranacademy';
// UPI details for fee payments (from the academy's PhonePe QR).
const kUpiId = '9234695027-2@ybl';
const kUpiName = 'Abdul Rab';
const kEmail = 'aziziquranacademy@gmail.com';

Future<bool> openUrl(String url) async {
  try {
    return await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

Future<bool> openWhatsApp(String text, {String? number}) =>
    openUrl('https://wa.me/${number ?? kWhatsAppDigits}?text=${Uri.encodeComponent(text)}');

Future<bool> openInstagram() => openUrl('https://instagram.com/$kInstagram');

Future<bool> openEmail() => openUrl('mailto:$kEmail');

Future<bool> callNumber(String number) => openUrl('tel:$number');

Future<void> shareText(String text) async {
  try {
    await Share.share(text);
  } catch (_) {}
}

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Campus Update's website and support contact, as given to the app stores.
abstract final class WebsiteLinks {
  static final home = Uri.parse('https://campusupdate.divacatech.com');
  static final terms = Uri.parse('https://campusupdate.divacatech.com/terms');
  static final privacy = Uri.parse(
    'https://campusupdate.divacatech.com/privacy',
  );

  static const supportEmail = 'divacacampusupdate@gmail.com';

  /// Opens [url] in a browser shown over the app, so Back returns to where
  /// the user was. False if no browser could open it.
  static Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.inAppBrowserView);
    } on PlatformException {
      return false;
    }
  }

  /// Starts an email to support in the phone's mail app. False if there is
  /// no mail app to hand it to.
  static Future<bool> emailSupport() async {
    try {
      return await launchUrl(
        Uri(
          scheme: 'mailto',
          path: supportEmail,
          query: 'subject=${Uri.encodeComponent('Campus Update support')}',
        ),
      );
    } on PlatformException {
      return false;
    }
  }
}

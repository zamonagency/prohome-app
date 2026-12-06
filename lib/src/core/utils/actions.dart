import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/settings_controller.dart';

Future<void> dialPhone(BuildContext context, String phone) async {
  final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (clean.isEmpty) return;
  final uri = Uri(scheme: 'tel', path: clean);
  // canLaunchUrl iOS'da LSApplicationQueriesSchemes'ga bog'liq — to'g'ridan
  // to'g'ri ochishga urinib, natijaga qaraymiz.
  if (!await _tryLaunch(uri, LaunchMode.platformDefault) && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${stringsOf(context)('action.call_failed')}: $clean'),
      ),
    );
  }
}

Future<void> openTelegram(BuildContext context, String phone) async {
  final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (clean.isEmpty) return;
  final uri = Uri.parse('https://t.me/$clean');
  if (!await _tryLaunch(uri, LaunchMode.externalApplication) &&
      context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(stringsOf(context)('action.telegram_not_found'))),
    );
  }
}

Future<void> openUrlExternal(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  if (!await _tryLaunch(uri, LaunchMode.externalApplication) &&
      context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${stringsOf(context)('action.open_failed')}: $url'),
      ),
    );
  }
}

Future<bool> _tryLaunch(Uri uri, LaunchMode mode) async {
  try {
    return await launchUrl(uri, mode: mode);
  } catch (_) {
    return false;
  }
}

Future<void> shareText(String text) =>
    SharePlus.instance.share(ShareParams(text: text));

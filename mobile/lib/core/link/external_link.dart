import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Havolani boshqa ilovada ochadi. Ochilmasa, `false`.
Future<bool> openExternalLink(Uri link) async {
  try {
    return await launchUrl(link, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false; // Android ilova topilmaganda xato qaytaradi
  }
}

final externalLinkProvider = Provider<Future<bool> Function(Uri link)>(
  (_) => openExternalLink,
);

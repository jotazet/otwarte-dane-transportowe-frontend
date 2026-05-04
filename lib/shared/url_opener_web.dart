// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<bool> openExternalUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) {
    return false;
  }

  html.window.open(url, '_blank', 'noopener,noreferrer');
  return true;
}

import 'dart:io';

Future<bool> openExternalUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) {
    return false;
  }

  final commandAndArgs = _commandAndArgs(url);
  if (commandAndArgs == null) {
    return false;
  }

  try {
    await Process.start(
      commandAndArgs.$1,
      commandAndArgs.$2,
      mode: ProcessStartMode.detached,
    );
    return true;
  } on ProcessException {
    return false;
  } on UnsupportedError {
    return false;
  }
}

(String, List<String>)? _commandAndArgs(String url) {
  if (Platform.isLinux) {
    return ('xdg-open', [url]);
  }
  if (Platform.isMacOS) {
    return ('open', [url]);
  }
  if (Platform.isWindows) {
    return ('rundll32', ['url.dll,FileProtocolHandler', url]);
  }
  return null;
}

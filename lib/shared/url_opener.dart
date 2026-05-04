export 'url_opener_stub.dart'
    if (dart.library.html) 'url_opener_web.dart'
    if (dart.library.io) 'url_opener_io.dart';

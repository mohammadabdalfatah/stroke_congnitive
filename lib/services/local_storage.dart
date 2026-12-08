// Chooses the right storage backend for the current platform.
// On web we use the browser's localStorage; elsewhere we use files.
export 'local_storage_io.dart'
    if (dart.library.html) 'local_storage_web.dart';

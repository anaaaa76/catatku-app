import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Inisialisasi sqflite.
///
/// - Android/iOS: sqflite sudah menyediakan databaseFactory bawaan, jadi tidak perlu FFI.
/// - Windows/Linux/macOS (desktop): perlu databaseFactoryFfi.
Future<void> initSqflite() async {
  if (Platform.isAndroid || Platform.isIOS) {
    return;
  }

  databaseFactory = databaseFactoryFfi;
}




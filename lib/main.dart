import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app.dart';
import 'services/hijri_calendar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _useFfiSqliteOnDesktop();
  // Reads the stored Hijri day correction before the first frame -- offline,
  // one prefs read. The refresh that may change it is deliberately not
  // awaited: the app must start identically with or without a network.
  await HijriCalendarSync.load();
  unawaited(HijriCalendarSync.refresh());
  runApp(const AzkarApp());
}

/// sqflite ships a native implementation for Android and iOS only. Without
/// this, a desktop build opens fine and then fails the moment anyone taps a
/// hadith book -- and running the app on the desktop is how it gets exercised
/// end to end on a machine with no phone attached.
void _useFfiSqliteOnDesktop() {
  if (kIsWeb) return;
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

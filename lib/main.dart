import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/di/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ─── System UI ───
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // ─── تهيئة Supabase ───
  // ⚠️ استبدل هذه القيم بمعلومات مشروعك على Supabase
  await Supabase.initialize(
    url: 'https://bosdxuyfplshrymgjfkm.supabase.co',
    // ignore: deprecated_member_use
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJvc2R4dXlmcGxzaHJ5bWdqZmttIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk3NTQ5NDcsImV4cCI6MjEwNTMzMDk0N30.RFGprF5CRFdl6YKWjE2c93xYkqKPv2t8hF9SMs7fB9Y',
  );

  // ─── تهيئة حقن الاعتماديات ───
  await configureDependencies();

  // ─── تشغيل التطبيق ───
  runApp(const App());
}

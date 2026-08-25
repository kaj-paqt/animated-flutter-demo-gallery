import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'shared/theme/app_theme.dart';
import 'shell/demo_gallery_scaffold.dart';

class _AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };
}

class MockupGalleryApp extends StatefulWidget {
  const MockupGalleryApp({super.key});

  @override
  State<MockupGalleryApp> createState() => _MockupGalleryAppState();
}

class _MockupGalleryAppState extends State<MockupGalleryApp> {
  ThemeMode _themeMode = ThemeMode.light;
  bool _shareUsageData = false;
  bool _richMotion = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mockup Demo Gallery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      scrollBehavior: _AppScrollBehavior(),
      home: DemoGalleryScaffold(
        themeMode: _themeMode,
        shareUsageData: _shareUsageData,
        richMotion: _richMotion,
        onThemeModeChanged: (themeMode) => setState(() {
          _themeMode = themeMode;
        }),
        onShareUsageDataChanged: (value) => setState(() {
          _shareUsageData = value;
        }),
        onRichMotionChanged: (value) => setState(() {
          _richMotion = value;
        }),
      ),
    );
  }
}

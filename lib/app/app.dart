import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/services/app_state.dart';
import '../features/splash/splash_screen.dart';
import 'theme/app_theme.dart';

class GestuLensApp extends StatelessWidget {
  const GestuLensApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: MaterialApp(
        title: 'GestuLens',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const SplashScreen(),
      ),
    );
  }
}

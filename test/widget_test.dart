import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestulens/app/theme/app_theme.dart';
import 'package:gestulens/core/constants/app_constants.dart';

void main() {
  testWidgets('GestuLens branding constants render', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(AppConstants.appName),
                Text(AppConstants.tagline),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('GestuLens'), findsOneWidget);
    expect(find.text('See the Sign. Spell the Word.'), findsOneWidget);
  });
}

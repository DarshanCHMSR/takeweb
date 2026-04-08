import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:takeweb_demo/main.dart';

void main() {
  testWidgets('renders the posts app shell', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}

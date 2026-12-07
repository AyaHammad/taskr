import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:taskr/screens/error_screen.dart';
import 'package:taskr/router/app_router.dart';

void main() {
  test('initial location resolves to /', () {
    expect(appRouter.routeInformationProvider.value.uri.path, '/');
  });

  test('task detail route matches /task/1', () {
    final match = appRouter.configuration.findMatch(Uri.parse('/task/1'));

    expect(match.matches, isNotEmpty);
    expect(match.pathParameters['id'], '1');
  });

  testWidgets('unknown path routes to error screen', (tester) async {
    final router = GoRouter(
      initialLocation: '/unknown',
      routes: appRouter.configuration.routes,
      errorBuilder: (context, state) => const ErrorScreen(),
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);
  });
}

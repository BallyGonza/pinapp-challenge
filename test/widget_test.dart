import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinapp_challenge/app.dart';

void main() {
  testWidgets('App renders post list screen', (WidgetTester tester) async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<List<dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: [],
              ),
            );
          },
        ),
      );

    await tester.pumpWidget(PinAppChallengeApp(dio: dio));
    await tester.pump();

    expect(find.text('Posts'), findsOneWidget);

    await tester.pumpAndSettle();
  });
}

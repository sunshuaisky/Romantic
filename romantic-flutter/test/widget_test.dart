import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:romantic_app/core/config/app_config.dart';
import 'package:romantic_app/core/network/api_client.dart';
import 'package:romantic_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    ApiClient.init(baseUrl: AppConfig.apiBaseUrl);
    await tester.pumpWidget(const ProviderScope(child: RomanticApp()));
    await tester.pump();
  });
}

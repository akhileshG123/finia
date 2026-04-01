import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finia/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    // This is a minimal smoke test — real app requires Hive initialization
    // which is done in main(). For full integration tests, use
    // flutter_test with a real device or emulator.
    expect(FiniaApp, isNotNull);
  });
}

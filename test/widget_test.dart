import 'package:flutter_test/flutter_test.dart';

import 'package:orderflow/app/app.dart';
import 'package:orderflow/main.dart';

void main() {
  test('MyApp uses the Orderflow app shell', () {
    expect(const MyApp(), isA<OrderflowApp>());
  });
}

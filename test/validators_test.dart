import 'package:flutter_test/flutter_test.dart';
import 'package:servicehive/utils/validators.dart';

void main() {
  test('email format is checked', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('abc'), isNotNull);
    expect(Validators.email('a@test.com'), isNull);
  });

  test('passwords must match', () {
    expect(Validators.confirmPassword('abc123', 'abc124'), isNotNull);
    expect(Validators.confirmPassword('abc123', 'abc123'), isNull);
  });
}

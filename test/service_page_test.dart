import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servicehive/pages/service_page.dart';
import 'package:servicehive/services/service_repository.dart';

void main() {
  testWidgets('delete asks for confirmation first', (tester) async {
    final repo = ServiceRepository('u1', firestore: FakeFirebaseFirestore());
    await repo.add('Repair', 'Fix laptops', 'repair');

    await tester.pumpWidget(
      MaterialApp(
        home: ServicePage(
          user: MockUser(uid: 'u1', email: 'a@test.com'),
          repository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Cancel keeps the item.
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Repair'), findsOneWidget);

    // Confirm removes it.
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Repair'), findsNothing);
  });
}

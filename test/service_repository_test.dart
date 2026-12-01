import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servicehive/services/service_repository.dart';

void main() {
  test('create, read, update and delete a service', () async {
    final repo = ServiceRepository('u1', firestore: FakeFirebaseFirestore());

    await repo.add('Repair', 'Fix laptops', 'repair');
    var items = await repo.watchAll().first;
    expect(items.single.title, 'Repair');
    expect(items.single.description, 'Fix laptops');

    await repo.update(items.single.id, 'IT Repair', 'Fix PCs', 'tech');
    items = await repo.watchAll().first;
    expect(items.single.title, 'IT Repair');
    expect(items.single.iconKey, 'tech');

    await repo.delete(items.single.id);
    expect(await repo.watchAll().first, isEmpty);
  });
}

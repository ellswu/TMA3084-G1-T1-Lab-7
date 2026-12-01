import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/service_item.dart';

/// All Firestore access. Data lives at users/{uid}/services/{serviceId}.
class ServiceRepository {
  ServiceRepository(String uid, {FirebaseFirestore? firestore})
    : _services = (firestore ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(uid)
          .collection('services');

  final CollectionReference<Map<String, dynamic>> _services;

  // Read (live updates)
  Stream<List<ServiceItem>> watchAll() {
    return _services
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ServiceItem.fromDoc).toList());
  }

  // Create
  Future<void> add(String title, String description, String icon) async {
    await _services.add({
      'title': title,
      'description': description,
      'icon': icon,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Update
  Future<void> update(
    String id,
    String title,
    String description,
    String icon,
  ) {
    return _services.doc(id).update({
      'title': title,
      'description': description,
      'icon': icon,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete
  Future<void> delete(String id) => _services.doc(id).delete();
}

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'catalog_seed.dart';
import 'models.dart';
import 'repository.dart';

/// Données partagées en temps réel avec Firebase (Firestore).
///
/// Collections :
///   vehicles/{id}    make, model, year, engine
///   categories/{id}  label, order
///   shops/{id}       name, rating, eta, deliveryFee
///   parts/{id}       categoryId, name, brand, reference, price, shopId, inStock, fits[]
///   orders/{id}      customerName, phone, address, target, pickup, lines[],
///                    deliveryFee, total, status, uid, createdAt
class FirestoreRepository implements Repository {
  final _db = FirebaseFirestore.instance;

  @override
  bool get isLive => true;

  @override
  Future<void> init() async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
    await _seedIfEmpty();
  }

  /// Remplit le catalogue la première fois (base vide, Firestore en mode test).
  Future<void> _seedIfEmpty() async {
    try {
      final existing = await _db.collection('categories').limit(1).get();
      if (existing.docs.isNotEmpty) return;
      final batch = _db.batch();
      for (var i = 0; i < CatalogSeed.vehicles.length; i++) {
        final v = CatalogSeed.vehicles[i];
        batch.set(_db.collection('vehicles').doc('v$i'), {
          'make': v.make, 'model': v.model, 'year': v.year, 'engine': v.engine,
        });
      }
      for (var i = 0; i < CatalogSeed.categories.length; i++) {
        final c = CatalogSeed.categories[i];
        batch.set(_db.collection('categories').doc(c.id),
            {'label': c.label, 'order': i});
      }
      for (final s in CatalogSeed.shops) {
        batch.set(_db.collection('shops').doc(s.id), {
          'name': s.name, 'rating': s.rating, 'eta': s.eta,
          'deliveryFee': s.deliveryFee,
        });
      }
      for (final p in CatalogSeed.parts) {
        batch.set(_db.collection('parts').doc(p.id), {
          'categoryId': p.categoryId, 'name': p.name, 'brand': p.brand,
          'reference': p.reference, 'price': p.price, 'shopId': p.shopId,
          'inStock': p.inStock, 'fits': p.fits,
        });
      }
      await batch.commit();
    } on FirebaseException {
      // Règles fermées : le catalogue doit être rempli depuis la console.
    }
  }

  double _num(Object? v) => (v as num?)?.toDouble() ?? 0;

  @override
  Future<List<Vehicle>> vehicles() async {
    final q = await _db.collection('vehicles').get();
    return q.docs.map((d) {
      final m = d.data();
      return Vehicle(m['make'] ?? '', m['model'] ?? '',
          (m['year'] as num?)?.toInt() ?? 0, m['engine'] ?? '');
    }).toList();
  }

  @override
  Future<List<PartCategory>> categories() async {
    final q = await _db.collection('categories').orderBy('order').get();
    return q.docs
        .map((d) => PartCategory(d.id, d.data()['label'] ?? d.id))
        .toList();
  }

  @override
  Future<List<Shop>> shops() async {
    final q = await _db.collection('shops').get();
    return q.docs.map((d) {
      final m = d.data();
      return Shop(d.id, m['name'] ?? '', _num(m['rating']), m['eta'] ?? '',
          _num(m['deliveryFee']));
    }).toList();
  }

  Part _part(DocumentSnapshot<Map<String, dynamic>> d) {
      final m = d.data() ?? const <String, dynamic>{};
      return Part(
        id: d.id,
        categoryId: m['categoryId'] ?? '',
        name: m['name'] ?? '',
        brand: m['brand'] ?? '',
        reference: m['reference'] ?? '',
        price: _num(m['price']),
        shopId: m['shopId'] ?? '',
        inStock: m['inStock'] ?? true,
        fits: List<String>.from(m['fits'] ?? const []),
      );
  }

  @override
  Future<List<Part>> parts({required String categoryId, Vehicle? vehicle}) async {
    final q = await _db
        .collection('parts')
        .where('categoryId', isEqualTo: categoryId)
        .get();
    return q.docs
        .map(_part)
        .where((p) => vehicle == null || p.fitsVehicle(vehicle))
        .toList();
  }

  /// Catalogue petit : on filtre sur le téléphone. Pour des milliers de
  /// pièces, passer à un moteur de recherche (Algolia, Typesense…).
  @override
  Future<List<Part>> searchParts(String query, {Vehicle? vehicle}) async {
    final q = await _db.collection('parts').get();
    return q.docs
        .map(_part)
        .where((p) => matchesQuery(p, query))
        .where((p) => vehicle == null || p.fitsVehicle(vehicle))
        .toList();
  }

  @override
  Future<List<Part>> shopParts(String shopId) async {
    final q = await _db
        .collection('parts')
        .where('shopId', isEqualTo: shopId)
        .get();
    return q.docs.map(_part).toList();
  }

  @override
  Future<void> savePart(Part p) async {
    final data = {
      'categoryId': p.categoryId, 'name': p.name, 'brand': p.brand,
      'reference': p.reference, 'price': p.price, 'shopId': p.shopId,
      'inStock': p.inStock, 'fits': p.fits,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final col = _db.collection('parts');
    if (p.id.isEmpty) {
      await col.add(data);
    } else {
      await col.doc(p.id).set(data);
    }
  }

  @override
  Future<String> placeOrder(Order order, {required String pickup}) async {
    final ref = await _db.collection('orders').add({
      'customerName': order.customer.name,
      'phone': order.customer.phone,
      'address': order.customer.address,
      'target': order.target.name,
      'pickup': pickup,
      'lines': [
        for (final l in order.lines)
          {
            'partId': l.part.id,
            'name': l.part.name,
            'price': l.part.price,
            'qty': l.qty,
          }
      ],
      'deliveryFee': order.deliveryFee,
      'total': order.total,
      'status': OrderStatus.confirmed.name,
      'uid': FirebaseAuth.instance.currentUser?.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  @override
  Stream<OrderStatus> watchOrderStatus(String orderId) => _db
      .collection('orders')
      .doc(orderId)
      .snapshots()
      .map((d) => orderStatusFromName(d.data()?['status'] as String?));

  @override
  Stream<List<DeliveryJob>> watchJobs() => _db
      .collection('orders')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((q) => q.docs.map((d) {
            final m = d.data();
            return DeliveryJob(
              id: d.id,
              client: m['customerName'] ?? '',
              phone: m['phone'] ?? '',
              pickup: m['pickup'] ?? '',
              address: m['address'] ?? '',
              cashToCollect: _num(m['total']),
              status: orderStatusFromName(m['status'] as String?),
            );
          }).toList());

  @override
  Future<void> setOrderStatus(String orderId, OrderStatus status) => _db
      .collection('orders')
      .doc(orderId)
      .update({'status': status.name, 'updatedAt': FieldValue.serverTimestamp()});
}

import 'package:cloud_firestore/cloud_firestore.dart' hide Order, Settings;
import 'package:firebase_auth/firebase_auth.dart';
import '../config.dart';
import 'models.dart';
import 'repository.dart';
import 'seed.dart';

/// Données partagées (Firebase Firestore).
///   users/{uid}       name, phone, role, shopId, address
///   vehicles/{id}     make, model, year, engine
///   categories/{id}   label, order
///   shops/{id}        name, city, phone, active
///   parts/{id}        categoryId, name, brand, reference, price, shopId, stock, fits[]
///   orders/{id}       clientId, clientName, clientPhone, address, vehicle, target,
///                     lines[], shopIds[], deliveryFee, total, status,
///                     driverId, driverName, createdAt, updatedAt
class FirestoreRepository implements Repository {
  final _db = FirebaseFirestore.instance;

  @override
  bool get isLive => true;

  @override
  Future<String> signIn() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user!;
    await _seedIfEmpty();
    return user.uid;
  }

  Future<void> _seedIfEmpty() async {
    try {
      final any = await _db.collection('categories').limit(1).get();
      if (any.docs.isNotEmpty) return;
      final b = _db.batch();
      for (var i = 0; i < Seed.vehicles.length; i++) {
        final v = Seed.vehicles[i];
        b.set(_db.collection('vehicles').doc('v$i'),
            {'make': v.make, 'model': v.model, 'year': v.year, 'engine': v.engine});
      }
      for (var i = 0; i < Seed.categories.length; i++) {
        final c = Seed.categories[i];
        b.set(_db.collection('categories').doc(c.id), {'label': c.label, 'order': i});
      }
      for (final s in Seed.shops) {
        b.set(_db.collection('shops').doc(s.id), _shopMap(s));
      }
      for (final p in Seed.parts) {
        b.set(_db.collection('parts').doc(p.id), _partMap(p));
      }
      await b.commit();
    } on FirebaseException {
      // Règles fermées : remplir le catalogue depuis la console Firebase.
    }
  }

  @override
  Future<void> saveProfile(Profile p) =>
      _db.collection('users').doc(p.id).set(p.toMap());

  @override
  Future<Settings> settings() async {
    final d = await _db.collection('config').doc('settings').get();
    final m = d.data();
    return m == null ? AppConfig.defaults : Settings.fromMap(m, AppConfig.defaults);
  }

  @override
  Future<void> saveSettings(Settings s) =>
      _db.collection('config').doc('settings').set(s.toMap());

  @override
  Future<List<Vehicle>> vehicles() async {
    final q = await _db.collection('vehicles').get();
    final list = q.docs.map((d) => Vehicle.fromMap({...d.data(), 'id': d.id})).toList()
      ..sort((a, b) => a.makeModel.compareTo(b.makeModel));
    return list;
  }

  @override
  Future<void> saveVehicle(Vehicle v) async {
    final data = v.toMap()..remove('id');
    final col = _db.collection('vehicles');
    if (v.id.isEmpty) {
      await col.add(data);
    } else {
      await col.doc(v.id).set(data);
    }
  }

  @override
  Future<void> deleteVehicle(String id) => _db.collection('vehicles').doc(id).delete();

  @override
  Future<List<PartCategory>> categories() async {
    final q = await _db.collection('categories').orderBy('order').get();
    return q.docs.map((d) => PartCategory(d.id, d.data()['label'] ?? d.id)).toList();
  }

  Map<String, Object?> _shopMap(Shop s) =>
      {'name': s.name, 'city': s.city, 'phone': s.phone, 'active': s.active};

  @override
  Stream<List<Shop>> watchShops() =>
      _db.collection('shops').snapshots().map((q) => q.docs.map((d) {
            final m = d.data();
            return Shop(
              id: d.id,
              name: m['name'] ?? '',
              city: m['city'] ?? '',
              phone: m['phone'] ?? '',
              active: m['active'] ?? true,
            );
          }).toList());

  @override
  Future<void> saveShop(Shop s) async {
    final col = _db.collection('shops');
    if (s.id.isEmpty) {
      await col.add(_shopMap(s));
    } else {
      await col.doc(s.id).set(_shopMap(s));
    }
  }

  Map<String, Object?> _partMap(Part p) => {
        'categoryId': p.categoryId, 'name': p.name, 'brand': p.brand,
        'reference': p.reference, 'price': p.price, 'shopId': p.shopId,
        'stock': p.stock, 'fits': p.fits,
      };

  Part _part(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const <String, dynamic>{};
    return Part(
      id: d.id,
      categoryId: m['categoryId'] ?? '',
      name: m['name'] ?? '',
      brand: m['brand'] ?? '',
      reference: m['reference'] ?? '',
      price: (m['price'] as num?)?.toDouble() ?? 0,
      shopId: m['shopId'] ?? '',
      stock: (m['stock'] as num?)?.toInt() ?? 0,
      fits: List<String>.from(m['fits'] ?? const []),
    );
  }

  @override
  Future<List<Part>> parts({String? categoryId, String? shopId}) async {
    Query<Map<String, dynamic>> q = _db.collection('parts');
    if (categoryId != null) q = q.where('categoryId', isEqualTo: categoryId);
    if (shopId != null) q = q.where('shopId', isEqualTo: shopId);
    final r = await q.get();
    return r.docs.map(_part).toList();
  }

  @override
  Future<void> savePart(Part p) async {
    final col = _db.collection('parts');
    if (p.id.isEmpty) {
      await col.add(_partMap(p));
    } else {
      await col.doc(p.id).set(_partMap(p));
    }
  }

  @override
  Future<void> deletePart(String id) => _db.collection('parts').doc(id).delete();

  @override
  Future<String> placeOrder(Order o) async {
    final ref = _db.collection('orders').doc();
    final batch = _db.batch();
    // Le stock baisse avec la commande.
    for (final l in o.lines) {
      batch.update(_db.collection('parts').doc(l.partId),
          {'stock': FieldValue.increment(-l.qty)});
    }
    batch.set(ref, {
      'clientId': o.clientId,
      'clientName': o.clientName,
      'clientPhone': o.clientPhone,
      'address': o.address,
      'vehicle': o.vehicle,
      'target': o.target.name,
      'lines': [for (final l in o.lines) l.toMap()],
      'shopIds': o.shopIds,
      'deliveryFee': o.deliveryFee,
      'total': o.total,
      'status': OrderStatus.placed.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return ref.id;
  }

  Order _order(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const <String, dynamic>{};
    final ts = m['createdAt'];
    return Order(
      id: d.id,
      clientId: m['clientId'] ?? '',
      clientName: m['clientName'] ?? '',
      clientPhone: m['clientPhone'] ?? '',
      address: m['address'] ?? '',
      vehicle: m['vehicle'] ?? '',
      target: m['target'] == 'home' ? DeliveryTarget.home : DeliveryTarget.garage,
      lines: [
        for (final l in (m['lines'] as List? ?? const []))
          OrderLine.fromMap(Map<String, dynamic>.from(l as Map)),
      ],
      deliveryFee: (m['deliveryFee'] as num?)?.toDouble() ?? 0,
      status: statusFromName(m['status'] as String?),
      driverId: m['driverId'] as String?,
      driverName: m['driverName'] as String?,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  @override
  Stream<List<Order>> watchOrders(Profile? viewer) {
    if (viewer == null) return Stream.value(const []);
    final col = _db.collection('orders');
    Query<Map<String, dynamic>> q = switch (viewer.role) {
      Role.client => col.where('clientId', isEqualTo: viewer.id),
      Role.shop => col.where('shopIds', arrayContains: viewer.shopId ?? '-'),
      Role.driver || Role.admin => col.orderBy('createdAt', descending: true),
    };
    // Tri sur le téléphone : évite de créer des index dans la console.
    return q.limit(300).snapshots().map((r) =>
        r.docs.map(_order).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  @override
  Future<void> updateOrder(String id,
      {OrderStatus? status, String? driverId, String? driverName}) {
    return _db.collection('orders').doc(id).update({
      if (status != null) 'status': status.name,
      if (driverId != null) 'driverId': driverId,
      if (driverName != null) 'driverName': driverName,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

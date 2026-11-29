import 'dart:async';
import 'models.dart';
import 'seed.dart';

/// Accès aux données. Deux versions :
/// - [DemoRepository] : tout reste sur le téléphone (mode démo).
/// - FirestoreRepository : partagé en temps réel entre tous les téléphones.
abstract class Repository {
  bool get isLive;

  /// Connexion (anonyme pour l'instant). Renvoie l'identifiant de l'appareil.
  Future<String> signIn();
  Future<void> saveProfile(Profile p);

  Future<List<Vehicle>> vehicles();
  Future<List<PartCategory>> categories();

  Stream<List<Shop>> watchShops();
  Future<void> saveShop(Shop s);

  Future<List<Part>> parts({String? categoryId, String? shopId});
  Future<void> savePart(Part p);
  Future<void> deletePart(String id);

  Future<String> placeOrder(Order o);
  Stream<List<Order>> watchOrders();
  Future<void> updateOrder(String id,
      {OrderStatus? status, String? driverId, String? driverName});
}

/// Recherche : chaque mot doit apparaître dans le nom, la marque ou la réf.
bool matchesQuery(Part p, String q) {
  String n(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[ûüù]'), 'u')
      .replaceAll('ç', 'c')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه');
  final hay = n('${p.name} ${p.brand} ${p.reference}');
  return n(q)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .every(hay.contains);
}

class DemoRepository implements Repository {
  final _parts = List<Part>.of(Seed.parts);
  final _shops = List<Shop>.of(Seed.shops);
  final _orders = <Order>[];
  final _shopsCtrl = StreamController<List<Shop>>.broadcast();
  final _ordersCtrl = StreamController<List<Order>>.broadcast();
  int _seq = 0;

  String _id(String p) => '$p${DateTime.now().millisecondsSinceEpoch}${_seq++}';

  @override
  bool get isLive => false;

  @override
  Future<String> signIn() async => 'demo-user';
  @override
  Future<void> saveProfile(Profile p) async {}

  @override
  Future<List<Vehicle>> vehicles() async => Seed.vehicles;
  @override
  Future<List<PartCategory>> categories() async => Seed.categories;

  @override
  Stream<List<Shop>> watchShops() async* {
    yield List.of(_shops);
    yield* _shopsCtrl.stream;
  }

  @override
  Future<void> saveShop(Shop s) async {
    final i = _shops.indexWhere((x) => x.id == s.id);
    if (i < 0) {
      _shops.add(Shop(
          id: s.id.isEmpty ? _id('shop') : s.id,
          name: s.name, city: s.city, phone: s.phone, active: s.active));
    } else {
      _shops[i] = s;
    }
    _shopsCtrl.add(List.of(_shops));
  }

  @override
  Future<List<Part>> parts({String? categoryId, String? shopId}) async =>
      _parts
          .where((p) => categoryId == null || p.categoryId == categoryId)
          .where((p) => shopId == null || p.shopId == shopId)
          .toList();

  @override
  Future<void> savePart(Part p) async {
    final i = _parts.indexWhere((x) => x.id == p.id);
    if (p.id.isEmpty || i < 0) {
      _parts.add(p.copyWith(id: _id('part')));
    } else {
      _parts[i] = p;
    }
  }

  @override
  Future<void> deletePart(String id) async =>
      _parts.removeWhere((p) => p.id == id);

  @override
  Future<String> placeOrder(Order o) async {
    final id = _id('');
    _orders.insert(
        0,
        Order(
          id: id, clientId: o.clientId, clientName: o.clientName,
          clientPhone: o.clientPhone, address: o.address, vehicle: o.vehicle,
          target: o.target, lines: o.lines, deliveryFee: o.deliveryFee,
          status: OrderStatus.placed, createdAt: DateTime.now(),
        ));
    _ordersCtrl.add(List.of(_orders));
    return id;
  }

  @override
  Stream<List<Order>> watchOrders() async* {
    yield List.of(_orders);
    yield* _ordersCtrl.stream;
  }

  @override
  Future<void> updateOrder(String id,
      {OrderStatus? status, String? driverId, String? driverName}) async {
    final i = _orders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    _orders[i] = _orders[i]
        .copyWith(status: status, driverId: driverId, driverName: driverName);
    _ordersCtrl.add(List.of(_orders));
  }
}

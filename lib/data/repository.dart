import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import 'models.dart';
import 'seed.dart';

/// Accès aux données. Deux versions :
/// - [DemoRepository] : tout reste sur le téléphone (mode démo, sauvegardé).
/// - FirestoreRepository : partagé en temps réel entre tous les téléphones.
abstract class Repository {
  bool get isLive;

  /// Connexion (anonyme pour l'instant). Renvoie l'identifiant de l'appareil.
  Future<String> signIn();
  Future<void> saveProfile(Profile p);

  Future<Settings> settings();
  Future<void> saveSettings(Settings s);

  Future<List<Vehicle>> vehicles();
  Future<void> saveVehicle(Vehicle v);
  Future<void> deleteVehicle(String id);

  Future<List<PartCategory>> categories();

  Stream<List<Shop>> watchShops();
  Future<void> saveShop(Shop s);

  Future<List<Part>> parts({String? categoryId, String? shopId});
  Future<void> savePart(Part p);
  Future<void> deletePart(String id);

  Future<String> placeOrder(Order o);
  /// Commandes visibles par [viewer] : les siennes (client), celles de son
  /// magasin (magasin), toutes (livreur, admin). Vide si personne.
  Stream<List<Order>> watchOrders(Profile? viewer);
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

/// Mode démo : données gardées dans la mémoire du téléphone.
class DemoRepository implements Repository {
  static const _key = 'demo_data_v2';

  late List<Vehicle> _vehicles;
  late List<Part> _parts;
  late List<Shop> _shops;
  late List<Order> _orders;
  late Settings _settings;
  final _shopsCtrl = StreamController<List<Shop>>.broadcast();
  final _ordersCtrl = StreamController<List<Order>>.broadcast();
  int _seq = 0;
  Future<void>? _loading;

  String _id(String p) => '$p${DateTime.now().millisecondsSinceEpoch}${_seq++}';

  Future<void> _ready() => _loading ??= _load();

  Future<void> _load() async {
    _vehicles = [
      for (var i = 0; i < Seed.vehicles.length; i++) Seed.vehicles[i].withId('v$i')
    ];
    _parts = List.of(Seed.parts);
    _shops = List.of(Seed.shops);
    _orders = [];
    _settings = AppConfig.defaults;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final m = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      List<Map<String, dynamic>> list(String k) => [
            for (final e in (m[k] as List? ?? const []))
              Map<String, dynamic>.from(e as Map)
          ];
      if (m['vehicles'] != null) _vehicles = list('vehicles').map(Vehicle.fromMap).toList();
      if (m['parts'] != null) _parts = list('parts').map(Part.fromMap).toList();
      if (m['shops'] != null) _shops = list('shops').map(Shop.fromMap).toList();
      _orders = list('orders').map(Order.fromMap).toList();
      if (m['settings'] != null) {
        _settings = Settings.fromMap(
            Map<String, dynamic>.from(m['settings'] as Map), AppConfig.defaults);
      }
    } catch (_) {
      // Données illisibles : on repart des données de départ.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _key,
          jsonEncode({
            'vehicles': [for (final v in _vehicles) v.toMap()],
            'parts': [for (final p in _parts) p.toMap()],
            'shops': [for (final s in _shops) s.toMap()],
            'orders': [for (final o in _orders.take(300)) o.toMap()],
            'settings': _settings.toMap(),
          }));
    } catch (_) {}
  }

  @override
  bool get isLive => false;

  @override
  Future<String> signIn() async => 'demo-user';
  @override
  Future<void> saveProfile(Profile p) async {}

  @override
  Future<Settings> settings() async {
    await _ready();
    return _settings;
  }

  @override
  Future<void> saveSettings(Settings s) async {
    await _ready();
    _settings = s;
    await _persist();
  }

  @override
  Future<List<Vehicle>> vehicles() async {
    await _ready();
    return List.of(_vehicles);
  }

  @override
  Future<void> saveVehicle(Vehicle v) async {
    await _ready();
    final i = _vehicles.indexWhere((x) => x.id == v.id);
    if (v.id.isEmpty || i < 0) {
      _vehicles.add(v.withId(_id('v')));
    } else {
      _vehicles[i] = v;
    }
    await _persist();
  }

  @override
  Future<void> deleteVehicle(String id) async {
    await _ready();
    _vehicles.removeWhere((v) => v.id == id);
    await _persist();
  }

  @override
  Future<List<PartCategory>> categories() async => Seed.categories;

  @override
  Stream<List<Shop>> watchShops() async* {
    await _ready();
    yield List.of(_shops);
    yield* _shopsCtrl.stream;
  }

  @override
  Future<void> saveShop(Shop s) async {
    await _ready();
    final i = _shops.indexWhere((x) => x.id == s.id);
    if (s.id.isEmpty || i < 0) {
      _shops.add(s.withId(_id('shop')));
    } else {
      _shops[i] = s;
    }
    _shopsCtrl.add(List.of(_shops));
    await _persist();
  }

  @override
  Future<List<Part>> parts({String? categoryId, String? shopId}) async {
    await _ready();
    return _parts
        .where((p) => categoryId == null || p.categoryId == categoryId)
        .where((p) => shopId == null || p.shopId == shopId)
        .toList();
  }

  @override
  Future<void> savePart(Part p) async {
    await _ready();
    final i = _parts.indexWhere((x) => x.id == p.id);
    if (p.id.isEmpty || i < 0) {
      _parts.add(p.copyWith(id: _id('part')));
    } else {
      _parts[i] = p;
    }
    await _persist();
  }

  @override
  Future<void> deletePart(String id) async {
    await _ready();
    _parts.removeWhere((p) => p.id == id);
    await _persist();
  }

  @override
  Future<String> placeOrder(Order o) async {
    await _ready();
    final id = _id('');
    _orders.insert(
        0,
        Order(
          id: id, clientId: o.clientId, clientName: o.clientName,
          clientPhone: o.clientPhone, address: o.address, vehicle: o.vehicle,
          target: o.target, lines: o.lines, deliveryFee: o.deliveryFee,
          status: OrderStatus.placed, createdAt: DateTime.now(),
        ));
    // Le stock baisse comme dans un vrai magasin.
    for (final l in o.lines) {
      final i = _parts.indexWhere((p) => p.id == l.partId);
      if (i >= 0) {
        final p = _parts[i];
        _parts[i] = Part(
          id: p.id, categoryId: p.categoryId, name: p.name, brand: p.brand,
          reference: p.reference, price: p.price, shopId: p.shopId,
          stock: p.stock > l.qty ? p.stock - l.qty : 0, fits: p.fits,
        );
      }
    }
    _ordersCtrl.add(List.of(_orders));
    await _persist();
    return id;
  }

  @override
  Stream<List<Order>> watchOrders(Profile? viewer) async* {
    await _ready();
    yield List.of(_orders);
    yield* _ordersCtrl.stream;
  }

  @override
  Future<void> updateOrder(String id,
      {OrderStatus? status, String? driverId, String? driverName}) async {
    await _ready();
    final i = _orders.indexWhere((o) => o.id == id);
    if (i < 0) return;
    _orders[i] = _orders[i]
        .copyWith(status: status, driverId: driverId, driverName: driverName);
    _ordersCtrl.add(List.of(_orders));
    await _persist();
  }
}

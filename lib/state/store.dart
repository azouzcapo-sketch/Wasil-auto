import 'dart:async';
import 'package:flutter/foundation.dart';
import '../config.dart';
import '../data/models.dart';
import '../data/repository.dart';

/// Catalogue, panier et commandes, partagés par tous les écrans.
class Store extends ChangeNotifier {
  final Repository repo;
  Store(this.repo);

  bool get isLive => repo.isLive;

  List<Vehicle> vehicles = [];
  List<PartCategory> categories = [];
  List<Shop> shops = [];
  List<Order> orders = [];
  Vehicle? vehicle;
  bool ready = false;

  StreamSubscription<List<Shop>>? _shopsSub;
  StreamSubscription<List<Order>>? _ordersSub;

  Future<void> init() async {
    try {
      vehicles = await repo.vehicles();
      categories = await repo.categories();
    } catch (_) {}
    vehicle ??= vehicles.isNotEmpty ? vehicles.first : null;
    _shopsSub = repo.watchShops().listen((s) {
      shops = s;
      notifyListeners();
    });
    _ordersSub = repo.watchOrders().listen((o) {
      orders = o;
      notifyListeners();
    });
    ready = true;
    notifyListeners();
  }

  Shop? shopById(String id) {
    for (final s in shops) {
      if (s.id == id) return s;
    }
    return null;
  }

  String shopName(String id) => shopById(id)?.name ?? '—';

  String categoryLabel(String id) {
    for (final c in categories) {
      if (c.id == id) return c.label;
    }
    return id;
  }

  void selectVehicle(Vehicle v) {
    vehicle = v;
    notifyListeners();
  }

  // ---------------- Panier ----------------
  final Map<String, (Part, int)> _cart = {};
  DeliveryTarget target = DeliveryTarget.garage;

  List<(Part, int)> get cartItems => _cart.values.toList();
  int qtyOf(Part p) => _cart[p.id]?.$2 ?? 0;
  int get cartCount => _cart.values.fold(0, (s, e) => s + e.$2);
  double get cartSubtotal => _cart.values.fold(0.0, (s, e) => s + e.$1.price * e.$2);
  double get deliveryFee => cartCount == 0 ? 0 : AppConfig.deliveryFee;
  double get cartTotal => cartSubtotal + deliveryFee;

  void setQty(Part p, int q) {
    if (q <= 0) {
      _cart.remove(p.id);
    } else {
      _cart[p.id] = (p, q > p.stock && p.stock > 0 ? p.stock : q);
    }
    notifyListeners();
  }

  void setTarget(DeliveryTarget t) {
    target = t;
    notifyListeners();
  }

  Future<String> checkout(Profile client, String address) async {
    final order = Order(
      id: '',
      clientId: client.id,
      clientName: client.name,
      clientPhone: client.phone,
      address: address,
      vehicle: vehicle?.full ?? '',
      target: target,
      lines: [
        for (final (p, q) in _cart.values)
          OrderLine(partId: p.id, name: p.name, shopId: p.shopId, price: p.price, qty: q),
      ],
      deliveryFee: AppConfig.deliveryFee,
      status: OrderStatus.placed,
      createdAt: DateTime.now(),
    );
    final id = await repo.placeOrder(order);
    _cart.clear();
    notifyListeners();
    return id;
  }

  // ---------------- Commandes ----------------
  Order? orderById(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  List<Order> ordersOfClient(String clientId) =>
      orders.where((o) => o.clientId == clientId).toList();

  List<Order> ordersOfShop(String shopId) =>
      orders.where((o) => o.shopIds.contains(shopId)).toList();

  Future<void> setStatus(Order o, OrderStatus s) => repo.updateOrder(o.id, status: s);

  Future<void> takeOrder(Order o, Profile driver) => repo.updateOrder(o.id,
      status: OrderStatus.pickedUp, driverId: driver.id, driverName: driver.name);

  @override
  void dispose() {
    _shopsSub?.cancel();
    _ordersSub?.cancel();
    super.dispose();
  }
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/models.dart';
import '../data/repository.dart';

class AppState extends ChangeNotifier {
  final Repository repo;
  AppState(this.repo);

  bool get isLive => repo.isLive;

  // ---------- Catalogue ----------
  List<Vehicle> vehicles = [];
  List<PartCategory> categories = [];
  List<Shop> shops = [];
  Vehicle? vehicle;

  String shopName(String id) {
    for (final s in shops) {
      if (s.id == id) return s.name;
    }
    return id;
  }

  // ---------- Panier ----------
  final Map<String, (Part, int)> _cart = {};
  DeliveryTarget target = DeliveryTarget.garage;
  static const double deliveryFee = 5;

  // ---------- Commande en cours ----------
  String? activeOrderId;
  OrderStatus activeStatus = OrderStatus.confirmed;
  double activeTotal = 0;
  DeliveryTarget activeTarget = DeliveryTarget.garage;
  StreamSubscription<OrderStatus>? _orderSub;

  // ---------- Livreur ----------
  List<DeliveryJob> jobs = [];
  bool online = true;
  StreamSubscription<List<DeliveryJob>>? _jobsSub;

  Future<void> init() async {
    vehicles = await repo.vehicles();
    categories = await repo.categories();
    shops = await repo.shops();
    vehicle ??= vehicles.isNotEmpty ? vehicles.first : null;
    _jobsSub = repo.watchJobs().listen((list) {
      jobs = list;
      notifyListeners();
    });
    notifyListeners();
  }

  void selectVehicle(Vehicle v) {
    vehicle = v;
    _cart.clear(); // les pièces dépendent du véhicule
    notifyListeners();
  }

  int qtyOf(Part p) => _cart[p.id]?.$2 ?? 0;

  void setQty(Part p, int q) {
    if (q <= 0) {
      _cart.remove(p.id);
    } else {
      _cart[p.id] = (p, q);
    }
    notifyListeners();
  }

  int get cartCount => _cart.values.fold(0, (s, e) => s + e.$2);
  double get cartSubtotal =>
      _cart.values.fold(0.0, (s, e) => s + e.$1.price * e.$2);
  double get cartTotal => cartCount == 0 ? 0 : cartSubtotal + deliveryFee;

  void setTarget(DeliveryTarget t) {
    target = t;
    notifyListeners();
  }

  Future<void> placeOrder(Customer customer) async {
    final order = Order(
      id: '',
      lines: _cart.values.map((e) => OrderLine(e.$1, e.$2)).toList(),
      target: target,
      deliveryFee: deliveryFee,
      createdAt: DateTime.now(),
      customer: customer,
    );
    final pickup = order.lines.map((l) => shopName(l.part.shopId)).toSet().join(', ');
    final id = await repo.placeOrder(order, pickup: pickup);
    activeOrderId = id;
    activeTotal = order.total;
    activeTarget = order.target;
    activeStatus = OrderStatus.confirmed;
    _cart.clear();
    await _orderSub?.cancel();
    _orderSub = repo.watchOrderStatus(id).listen((s) {
      activeStatus = s;
      notifyListeners();
    });
    notifyListeners();
  }

  /// Démo sans livreur : faire avancer sa propre commande.
  Future<void> advanceOrder() async {
    final id = activeOrderId;
    if (id == null) return;
    final i = trackingSteps.indexOf(activeStatus);
    if (i < 0 || i >= trackingSteps.length - 1) return;
    await repo.setOrderStatus(id, trackingSteps[i + 1]);
  }

  void toggleOnline() {
    online = !online;
    notifyListeners();
  }

  Future<void> setJobStatus(DeliveryJob job, OrderStatus s) =>
      repo.setOrderStatus(job.id, s);

  int get deliveredCount =>
      jobs.where((j) => j.status == OrderStatus.delivered).length;
  double get cashCollected => jobs
      .where((j) => j.status == OrderStatus.delivered)
      .fold(0.0, (s, j) => s + j.cashToCollect);
  double get earnings => deliveredCount * 6.0; // [TARIF PAR COURSE]

  @override
  void dispose() {
    _orderSub?.cancel();
    _jobsSub?.cancel();
    super.dispose();
  }
}

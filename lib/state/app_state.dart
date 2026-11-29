import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/models.dart';
import '../data/repository.dart';

class AppState extends ChangeNotifier {
  final Repository repo;
  AppState(this.repo);

  // ---------- Client ----------
  List<Vehicle> vehicles = [];
  List<PartCategory> categories = [];
  List<Shop> shops = [];
  Vehicle? vehicle;
  final Map<String, (Part, int)> _cart = {};
  DeliveryTarget target = DeliveryTarget.garage;
  Order? activeOrder;
  Timer? _trackingTimer;

  static const double deliveryFee = 5;

  Future<void> init() async {
    vehicles = await repo.vehicles();
    categories = await repo.categories();
    shops = await repo.shops();
    vehicle ??= vehicles.isNotEmpty ? vehicles.first : null;
    jobs = await repo.driverJobs();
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

  Future<Order> placeOrder() async {
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString().substring(7),
      lines: _cart.values.map((e) => OrderLine(e.$1, e.$2)).toList(),
      target: target,
      deliveryFee: deliveryFee,
      createdAt: DateTime.now(),
    );
    activeOrder = await repo.placeOrder(order);
    _cart.clear();
    _startDemoTracking();
    notifyListeners();
    return activeOrder!;
  }

  /// Démo : avance le statut toutes les 20 s. En production, le statut
  /// viendra du serveur (push / websocket).
  void _startDemoTracking() {
    _trackingTimer?.cancel();
    _trackingTimer = Timer.periodic(const Duration(seconds: 20), (t) {
      final o = activeOrder;
      if (o == null || o.status == OrderStatus.delivered) {
        t.cancel();
        return;
      }
      advanceOrder();
    });
  }

  void advanceOrder() {
    final o = activeOrder;
    if (o == null || o.status == OrderStatus.delivered) return;
    o.status = OrderStatus.values[o.status.index + 1];
    notifyListeners();
  }

  // ---------- Livreur ----------
  List<DeliveryJob> jobs = [];
  bool online = true;

  void toggleOnline() {
    online = !online;
    notifyListeners();
  }

  Future<void> setJobStatus(DeliveryJob job, JobStatus s) async {
    job.status = s;
    await repo.updateJob(job);
    notifyListeners();
  }

  int get deliveredCount =>
      jobs.where((j) => j.status == JobStatus.delivered).length;
  double get cashCollected => jobs
      .where((j) => j.status == JobStatus.delivered)
      .fold(0.0, (s, j) => s + j.cashToCollect);
  double get earnings => deliveredCount * 6.0; // [TARIF PAR COURSE]

  @override
  void dispose() {
    _trackingTimer?.cancel();
    super.dispose();
  }
}

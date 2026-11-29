import 'dart:async';
import 'catalog_seed.dart';
import 'models.dart';

/// Contrat d'accès aux données. Deux implémentations :
/// - [MockRepository] : données fictives en mémoire (sans Firebase).
/// - FirestoreRepository : données partagées en temps réel (Firebase).
abstract class Repository {
  /// Connexion, préparation des données.
  Future<void> init();

  Future<List<Vehicle>> vehicles();
  Future<List<PartCategory>> categories();
  Future<List<Shop>> shops();
  Future<List<Part>> parts({required String categoryId, Vehicle? vehicle});

  /// Enregistre la commande et renvoie son identifiant.
  Future<String> placeOrder(Order order, {required String pickup});

  /// Statut d'une commande, en temps réel.
  Stream<OrderStatus> watchOrderStatus(String orderId);

  /// Courses du livreur (les commandes), en temps réel.
  Stream<List<DeliveryJob>> watchJobs();

  Future<void> setOrderStatus(String orderId, OrderStatus status);

  /// Vrai si les données sont partagées entre téléphones.
  bool get isLive;
}

class MockRepository implements Repository {
  final _jobs = <DeliveryJob>[
    DeliveryJob(id: 'demo1', client: 'Garage Slim', phone: '+216 00 000 000', pickup: 'Auto Pièces Ennour', address: 'Ben Arous, zone industrielle', cashToCollect: 90),
    DeliveryJob(id: 'demo2', client: 'Youssef K.', phone: '+216 00 000 000', pickup: 'Batterie Center Radès', address: 'Radès, cité Mellaha', cashToCollect: 245),
  ];
  final _changes = StreamController<void>.broadcast();

  Future<T> _delay<T>(T v) =>
      Future.delayed(const Duration(milliseconds: 200), () => v);

  @override
  bool get isLive => false;

  @override
  Future<void> init() async {}

  @override
  Future<List<Vehicle>> vehicles() => _delay(CatalogSeed.vehicles);
  @override
  Future<List<PartCategory>> categories() => _delay(CatalogSeed.categories);
  @override
  Future<List<Shop>> shops() => _delay(CatalogSeed.shops);

  @override
  Future<List<Part>> parts({required String categoryId, Vehicle? vehicle}) =>
      _delay(CatalogSeed.parts
          .where((p) => p.categoryId == categoryId)
          .where((p) => vehicle == null || p.fitsVehicle(vehicle))
          .toList());

  @override
  Future<String> placeOrder(Order order, {required String pickup}) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    _jobs.insert(
        0,
        DeliveryJob(
          id: id,
          client: order.customer.name,
          phone: order.customer.phone,
          pickup: pickup,
          address: order.customer.address,
          cashToCollect: order.total,
        ));
    _changes.add(null);
    return _delay(id);
  }

  OrderStatus _statusOf(String id) {
    for (final j in _jobs) {
      if (j.id == id) return j.status;
    }
    return OrderStatus.confirmed;
  }

  @override
  Stream<OrderStatus> watchOrderStatus(String orderId) async* {
    yield _statusOf(orderId);
    await for (final _ in _changes.stream) {
      yield _statusOf(orderId);
    }
  }

  @override
  Stream<List<DeliveryJob>> watchJobs() async* {
    yield List.of(_jobs);
    await for (final _ in _changes.stream) {
      yield List.of(_jobs);
    }
  }

  @override
  Future<void> setOrderStatus(String orderId, OrderStatus status) async {
    for (final j in _jobs) {
      if (j.id == orderId) j.status = status;
    }
    _changes.add(null);
  }
}

import 'models.dart';

/// Contrat d'accès aux données. Aujourd'hui : données fictives en mémoire.
/// Demain : remplacer [MockRepository] par une implémentation API
/// (REST, Firebase, Supabase…) sans toucher aux écrans.
abstract class Repository {
  Future<List<Vehicle>> vehicles();
  Future<List<PartCategory>> categories();
  Future<List<Shop>> shops();
  Future<List<Part>> parts({required String categoryId, Vehicle? vehicle});
  Future<Order> placeOrder(Order order);
  Future<List<DeliveryJob>> driverJobs();
  Future<void> updateJob(DeliveryJob job);
}

class MockRepository implements Repository {
  static const _vehicles = [
    Vehicle('Peugeot', '208', 2019, '1.2 essence'),
    Vehicle('Kia', 'Picanto', 2021, '1.0'),
    Vehicle('Volkswagen', 'Polo', 2016, '1.4 diesel'),
  ];

  static const _categories = [
    PartCategory('brakes', 'Freinage'),
    PartCategory('filters', 'Filtres'),
    PartCategory('battery', 'Batteries'),
    PartCategory('oil', 'Huiles'),
    PartCategory('lights', 'Éclairage'),
    PartCategory('tyres', 'Pneus'),
  ];

  static const _shops = [
    Shop('ennour', 'Auto Pièces Ennour', 4.8, '1h–2h', 5),
    Shop('megrine', 'Pièces Rapides Mégrine', 4.6, '2h', 6),
    Shop('rades', 'Batterie Center Radès', 4.7, '1h30', 5),
  ];

  // [MARQUE] / [RÉF] : à remplacer par le vrai catalogue des magasins.
  static const _parts = [
    Part(id: 'p1', categoryId: 'brakes', name: 'Plaquettes de frein avant', brand: '[MARQUE]', reference: '[RÉF]', price: 85, shopId: 'ennour', fits: ['Peugeot 208', 'Volkswagen Polo']),
    Part(id: 'p2', categoryId: 'brakes', name: 'Disques de frein avant (x2)', brand: '[MARQUE]', reference: '[RÉF]', price: 210, shopId: 'ennour', fits: ['Peugeot 208']),
    Part(id: 'p3', categoryId: 'brakes', name: 'Mâchoires de frein arrière', brand: '[MARQUE]', reference: '[RÉF]', price: 95, shopId: 'megrine', inStock: false, fits: ['Peugeot 208', 'Kia Picanto']),
    Part(id: 'p4', categoryId: 'brakes', name: 'Liquide de frein DOT 4 — 1 L', brand: '[MARQUE]', reference: '[RÉF]', price: 28, shopId: 'ennour'),
    Part(id: 'p5', categoryId: 'filters', name: 'Filtre à huile', brand: '[MARQUE]', reference: '[RÉF]', price: 22, shopId: 'megrine', fits: ['Peugeot 208', 'Kia Picanto']),
    Part(id: 'p6', categoryId: 'filters', name: 'Filtre à air', brand: '[MARQUE]', reference: '[RÉF]', price: 35, shopId: 'megrine', fits: ['Peugeot 208', 'Volkswagen Polo']),
    Part(id: 'p7', categoryId: 'filters', name: 'Filtre habitacle', brand: '[MARQUE]', reference: '[RÉF]', price: 30, shopId: 'ennour'),
    Part(id: 'p8', categoryId: 'battery', name: 'Batterie 12V 60Ah', brand: '[MARQUE]', reference: '[RÉF]', price: 245, shopId: 'rades'),
    Part(id: 'p9', categoryId: 'battery', name: 'Batterie 12V 45Ah', brand: '[MARQUE]', reference: '[RÉF]', price: 190, shopId: 'rades', fits: ['Kia Picanto']),
    Part(id: 'p10', categoryId: 'oil', name: 'Huile moteur 5W30 — 4 L', brand: '[MARQUE]', reference: '[RÉF]', price: 95, shopId: 'ennour'),
    Part(id: 'p11', categoryId: 'oil', name: 'Liquide de refroidissement — 5 L', brand: '[MARQUE]', reference: '[RÉF]', price: 32, shopId: 'megrine'),
    Part(id: 'p12', categoryId: 'lights', name: 'Ampoule H7 (x2)', brand: '[MARQUE]', reference: '[RÉF]', price: 24, shopId: 'ennour'),
    Part(id: 'p13', categoryId: 'lights', name: 'Feu arrière gauche', brand: '[MARQUE]', reference: '[RÉF]', price: 160, shopId: 'megrine', fits: ['Peugeot 208']),
    Part(id: 'p14', categoryId: 'tyres', name: 'Pneu 185/65 R15', brand: '[MARQUE]', reference: '[RÉF]', price: 210, shopId: 'rades', fits: ['Peugeot 208', 'Volkswagen Polo']),
    Part(id: 'p15', categoryId: 'tyres', name: 'Pneu 175/65 R14', brand: '[MARQUE]', reference: '[RÉF]', price: 175, shopId: 'rades', fits: ['Kia Picanto']),
  ];

  final List<DeliveryJob> _jobs = [
    DeliveryJob(id: 'j1', client: 'Garage Slim', phone: '+216 00 000 000', pickup: 'Auto Pièces Ennour', address: 'Ben Arous, zone industrielle', cashToCollect: 90),
    DeliveryJob(id: 'j2', client: 'Youssef K.', phone: '+216 00 000 000', pickup: 'Batterie Center Radès', address: 'Radès, cité Mellaha', cashToCollect: 245),
    DeliveryJob(id: 'j3', client: 'Garage Nour Auto', phone: '+216 00 000 000', pickup: 'Pièces Rapides Mégrine', address: 'Mégrine, route de Sousse', cashToCollect: 133, status: JobStatus.delivered),
  ];

  Future<T> _delay<T>(T v) =>
      Future.delayed(const Duration(milliseconds: 250), () => v);

  @override
  Future<List<Vehicle>> vehicles() => _delay(_vehicles);
  @override
  Future<List<PartCategory>> categories() => _delay(_categories);
  @override
  Future<List<Shop>> shops() => _delay(_shops);

  @override
  Future<List<Part>> parts({required String categoryId, Vehicle? vehicle}) =>
      _delay(_parts
          .where((p) => p.categoryId == categoryId)
          .where((p) => vehicle == null || p.fitsVehicle(vehicle))
          .toList());

  @override
  Future<Order> placeOrder(Order order) => _delay(order);

  @override
  Future<List<DeliveryJob>> driverJobs() => _delay(_jobs);

  @override
  Future<void> updateJob(DeliveryJob job) => _delay(null);

  static Shop shopById(String id) => _shops.firstWhere((s) => s.id == id);
}

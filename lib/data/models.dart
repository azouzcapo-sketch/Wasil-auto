class Vehicle {
  final String make;
  final String model;
  final int year;
  final String engine;
  const Vehicle(this.make, this.model, this.year, this.engine);
  String get label => '$make $model · $year · $engine';
  String get makeModel => '$make $model';
  String get short => '$make $model · $year';
}

class PartCategory {
  final String id;
  final String label;
  const PartCategory(this.id, this.label);
}

class Shop {
  final String id;
  final String name;
  final double rating;
  final String eta;
  final double deliveryFee;
  const Shop(this.id, this.name, this.rating, this.eta, this.deliveryFee);
}

class Part {
  final String id;
  final String categoryId;
  final String name;
  final String brand;
  final String reference;
  final double price;
  final String shopId;
  final bool inStock;
  /// Modèles compatibles ("Peugeot 208"). Vide = universel.
  final List<String> fits;
  const Part({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.brand,
    required this.reference,
    required this.price,
    required this.shopId,
    this.inStock = true,
    this.fits = const [],
  });

  Part copyWith({
    String? id,
    String? categoryId,
    String? name,
    String? brand,
    String? reference,
    double? price,
    String? shopId,
    bool? inStock,
    List<String>? fits,
  }) =>
      Part(
        id: id ?? this.id,
        categoryId: categoryId ?? this.categoryId,
        name: name ?? this.name,
        brand: brand ?? this.brand,
        reference: reference ?? this.reference,
        price: price ?? this.price,
        shopId: shopId ?? this.shopId,
        inStock: inStock ?? this.inStock,
        fits: fits ?? this.fits,
      );

  bool fitsVehicle(Vehicle v) =>
      fits.isEmpty || fits.contains(v.makeModel);
}

enum DeliveryTarget { home, garage }

enum OrderStatus { confirmed, preparing, onTheWay, delivered, returned }

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
        OrderStatus.confirmed => 'Commande confirmée',
        OrderStatus.preparing => 'Pièces vérifiées et emballées',
        OrderStatus.onTheWay => 'En route',
        OrderStatus.delivered => 'Livrée',
        OrderStatus.returned => 'Retournée',
      };
}

OrderStatus orderStatusFromName(String? name) => OrderStatus.values
    .firstWhere((s) => s.name == name, orElse: () => OrderStatus.confirmed);

/// Les 4 étapes affichées au client (sans « retournée »).
const trackingSteps = [
  OrderStatus.confirmed,
  OrderStatus.preparing,
  OrderStatus.onTheWay,
  OrderStatus.delivered,
];

class Customer {
  final String name;
  final String phone;
  final String address;
  const Customer(this.name, this.phone, this.address);
}

class OrderLine {
  final Part part;
  final int qty;
  const OrderLine(this.part, this.qty);
  double get total => part.price * qty;
}

class Order {
  String id;
  final List<OrderLine> lines;
  final DeliveryTarget target;
  final double deliveryFee;
  final DateTime createdAt;
  final Customer customer;
  OrderStatus status;
  Order({
    required this.id,
    required this.lines,
    required this.target,
    required this.deliveryFee,
    required this.createdAt,
    required this.customer,
    this.status = OrderStatus.confirmed,
  });
  double get total =>
      lines.fold(0.0, (s, l) => s + l.total) + deliveryFee;
}

/// Une course vue par le livreur = une commande.
class DeliveryJob {
  final String id; // = id de la commande
  final String client;
  final String phone;
  final String pickup;
  final String address;
  final double cashToCollect;
  OrderStatus status;
  DeliveryJob({
    required this.id,
    required this.client,
    required this.phone,
    required this.pickup,
    required this.address,
    required this.cashToCollect,
    this.status = OrderStatus.confirmed,
  });

  bool get isOpen =>
      status != OrderStatus.delivered && status != OrderStatus.returned;
}

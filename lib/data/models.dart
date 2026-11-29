enum Role { client, shop, driver, admin }

extension RoleLabel on Role {
  String get label => switch (this) {
        Role.client => 'حريف',
        Role.shop => 'محل قطع غيار',
        Role.driver => 'ليفرور',
        Role.admin => 'Admin',
      };
}

/// Profil enregistré sur le téléphone.
class Profile {
  final String id; // uid Firebase ou id local
  final String name;
  final String phone;
  final Role role;
  final String? shopId; // si role == shop
  final String address; // adresse par défaut du client
  const Profile({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.shopId,
    this.address = '',
  });

  Map<String, Object?> toMap() => {
        'id': id, 'name': name, 'phone': phone, 'role': role.name,
        'shopId': shopId, 'address': address,
      };

  static Profile? fromMap(Map<String, Object?>? m) {
    if (m == null || m['name'] == null) return null;
    return Profile(
      id: (m['id'] ?? '') as String,
      name: m['name'] as String,
      phone: (m['phone'] ?? '') as String,
      role: Role.values.firstWhere((r) => r.name == m['role'],
          orElse: () => Role.client),
      shopId: m['shopId'] as String?,
      address: (m['address'] ?? '') as String,
    );
  }

  Profile copyWith({String? address, String? id}) => Profile(
        id: id ?? this.id, name: name, phone: phone, role: role,
        shopId: shopId, address: address ?? this.address,
      );
}

class Vehicle {
  final String make;
  final String model;
  final int year;
  final String engine;
  const Vehicle(this.make, this.model, this.year, this.engine);
  String get makeModel => '$make $model';
  String get label => '$make $model · $year';
  String get full => '$make $model · $year · $engine';
}

class PartCategory {
  final String id;
  final String label;
  const PartCategory(this.id, this.label);
}

class Shop {
  final String id;
  final String name;
  final String city;
  final String phone;
  final bool active;
  const Shop({
    required this.id,
    required this.name,
    required this.city,
    this.phone = '',
    this.active = true,
  });
}

class Part {
  final String id;
  final String categoryId;
  final String name;
  final String brand;
  final String reference;
  final double price;
  final String shopId;
  final int stock;
  /// Modèles compatibles ("Peugeot 208"). Vide = toutes les voitures.
  final List<String> fits;
  const Part({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.brand,
    required this.reference,
    required this.price,
    required this.shopId,
    this.stock = 5,
    this.fits = const [],
  });

  bool get inStock => stock > 0;
  bool fitsVehicle(Vehicle? v) =>
      v == null || fits.isEmpty || fits.contains(v.makeModel);

  Part copyWith({String? id}) => Part(
        id: id ?? this.id, categoryId: categoryId, name: name, brand: brand,
        reference: reference, price: price, shopId: shopId, stock: stock,
        fits: fits,
      );
}

enum OrderStatus { placed, ready, pickedUp, delivered, returned, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.placed => 'جديدة: المحل يحضّر',
        OrderStatus.ready => 'حاضرة: تستنّى الليفرور',
        OrderStatus.pickedUp => 'في الطريق',
        OrderStatus.delivered => 'توصلت',
        OrderStatus.returned => 'ترجعت',
        OrderStatus.cancelled => 'تلغات',
      };
  String get short => switch (this) {
        OrderStatus.placed => 'جديدة',
        OrderStatus.ready => 'حاضرة',
        OrderStatus.pickedUp => 'في الطريق',
        OrderStatus.delivered => 'توصلت',
        OrderStatus.returned => 'ترجعت',
        OrderStatus.cancelled => 'تلغات',
      };
  bool get isOpen =>
      this == OrderStatus.placed ||
      this == OrderStatus.ready ||
      this == OrderStatus.pickedUp;
}

OrderStatus statusFromName(String? n) => OrderStatus.values
    .firstWhere((s) => s.name == n, orElse: () => OrderStatus.placed);

/// Étapes affichées au client.
const trackingSteps = [
  OrderStatus.placed,
  OrderStatus.ready,
  OrderStatus.pickedUp,
  OrderStatus.delivered,
];

enum DeliveryTarget { home, garage }

class OrderLine {
  final String partId;
  final String name;
  final String shopId;
  final double price;
  final int qty;
  const OrderLine({
    required this.partId,
    required this.name,
    required this.shopId,
    required this.price,
    required this.qty,
  });
  double get total => price * qty;

  Map<String, Object?> toMap() =>
      {'partId': partId, 'name': name, 'shopId': shopId, 'price': price, 'qty': qty};

  static OrderLine fromMap(Map<String, dynamic> m) => OrderLine(
        partId: m['partId'] ?? '',
        name: m['name'] ?? '',
        shopId: m['shopId'] ?? '',
        price: (m['price'] as num?)?.toDouble() ?? 0,
        qty: (m['qty'] as num?)?.toInt() ?? 1,
      );
}

class Order {
  final String id;
  final String clientId;
  final String clientName;
  final String clientPhone;
  final String address;
  final String vehicle;
  final DeliveryTarget target;
  final List<OrderLine> lines;
  final double deliveryFee;
  final OrderStatus status;
  final String? driverId;
  final String? driverName;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.clientPhone,
    required this.address,
    required this.vehicle,
    required this.target,
    required this.lines,
    required this.deliveryFee,
    required this.status,
    required this.createdAt,
    this.driverId,
    this.driverName,
  });

  double get subtotal => lines.fold(0.0, (s, l) => s + l.total);
  double get total => subtotal + deliveryFee;
  List<String> get shopIds => {for (final l in lines) l.shopId}.toList();
  String get shortId =>
      id.length > 6 ? id.substring(0, 6).toUpperCase() : id.toUpperCase();

  Order copyWith({OrderStatus? status, String? driverId, String? driverName}) =>
      Order(
        id: id, clientId: clientId, clientName: clientName,
        clientPhone: clientPhone, address: address, vehicle: vehicle,
        target: target, lines: lines, deliveryFee: deliveryFee,
        status: status ?? this.status, createdAt: createdAt,
        driverId: driverId ?? this.driverId,
        driverName: driverName ?? this.driverName,
      );
}

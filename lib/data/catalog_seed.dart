import 'models.dart';

/// Catalogue de départ : utilisé par les données fictives et pour remplir
/// Firestore la première fois. [MARQUE] / [RÉF] : à remplacer par le vrai
/// catalogue des magasins.
class CatalogSeed {
  static const vehicles = [
    Vehicle('Peugeot', '208', 2019, '1.2 essence'),
    Vehicle('Kia', 'Picanto', 2021, '1.0'),
    Vehicle('Volkswagen', 'Polo', 2016, '1.4 diesel'),
  ];

  static const categories = [
    PartCategory('brakes', 'Freinage'),
    PartCategory('filters', 'Filtres'),
    PartCategory('battery', 'Batteries'),
    PartCategory('oil', 'Huiles'),
    PartCategory('lights', 'Éclairage'),
    PartCategory('tyres', 'Pneus'),
  ];

  static const shops = [
    Shop('ennour', 'Auto Pièces Ennour', 4.8, '1h–2h', 5),
    Shop('megrine', 'Pièces Rapides Mégrine', 4.6, '2h', 6),
    Shop('rades', 'Batterie Center Radès', 4.7, '1h30', 5),
  ];


  static const parts = [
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
}

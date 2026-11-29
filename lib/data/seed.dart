import 'models.dart';

/// Données de départ (démo, et premier remplissage de Firestore).
/// [MARQUE] / [RÉF] : à remplacer par le vrai catalogue des magasins.
class Seed {
  static const vehicles = [
    Vehicle('Peugeot', '208', 2019, '1.2 essence'),
    Vehicle('Peugeot', '301', 2018, '1.6 HDi'),
    Vehicle('Kia', 'Picanto', 2021, '1.0'),
    Vehicle('Volkswagen', 'Polo', 2016, '1.4 TDI'),
    Vehicle('Renault', 'Clio 4', 2017, '1.5 dCi'),
    Vehicle('Hyundai', 'i10', 2020, '1.0'),
  ];

  static const categories = [
    PartCategory('brakes', 'فرانات'),
    PartCategory('filters', 'فيلترات'),
    PartCategory('battery', 'باتريات'),
    PartCategory('oil', 'زيت وليكيد'),
    PartCategory('lights', 'ضو'),
    PartCategory('tyres', 'عجلات'),
    PartCategory('engine', 'موتور'),
    PartCategory('body', 'كاروسري'),
  ];

  static const shops = [
    Shop(id: 'shop1', name: 'محل قطع الغيار 1', city: 'تونس', phone: '+216 00 000 000'),
    Shop(id: 'shop2', name: 'محل قطع الغيار 2', city: 'بن عروس', phone: '+216 00 000 000'),
    Shop(id: 'shop3', name: 'محل قطع الغيار 3', city: 'أريانة', phone: '+216 00 000 000'),
  ];

  static const parts = [
    Part(id: 'p1', categoryId: 'brakes', name: 'بلاكيت فران قدّام', brand: '[MARQUE]', reference: '[RÉF]', price: 85, shopId: 'shop1', fits: ['Peugeot 208', 'Peugeot 301', 'Volkswagen Polo']),
    Part(id: 'p2', categoryId: 'brakes', name: 'ديسك فران قدّام (×2)', brand: '[MARQUE]', reference: '[RÉF]', price: 210, shopId: 'shop1', fits: ['Peugeot 208', 'Peugeot 301']),
    Part(id: 'p3', categoryId: 'brakes', name: 'ماشوار فران تالي', brand: '[MARQUE]', reference: '[RÉF]', price: 95, shopId: 'shop2', stock: 0, fits: ['Kia Picanto', 'Hyundai i10']),
    Part(id: 'p4', categoryId: 'brakes', name: 'ليكيد فران DOT 4 – 1L', brand: '[MARQUE]', reference: '[RÉF]', price: 28, shopId: 'shop2'),
    Part(id: 'p5', categoryId: 'filters', name: 'فيلتر زيت', brand: '[MARQUE]', reference: '[RÉF]', price: 22, shopId: 'shop2', fits: ['Peugeot 208', 'Peugeot 301', 'Renault Clio 4']),
    Part(id: 'p6', categoryId: 'filters', name: 'فيلتر هواء', brand: '[MARQUE]', reference: '[RÉF]', price: 35, shopId: 'shop1', fits: ['Volkswagen Polo', 'Renault Clio 4']),
    Part(id: 'p7', categoryId: 'filters', name: 'فيلتر كليماتيزور', brand: '[MARQUE]', reference: '[RÉF]', price: 30, shopId: 'shop3'),
    Part(id: 'p8', categoryId: 'battery', name: 'باتري 12V 60Ah', brand: '[MARQUE]', reference: '[RÉF]', price: 245, shopId: 'shop3'),
    Part(id: 'p9', categoryId: 'battery', name: 'باتري 12V 45Ah', brand: '[MARQUE]', reference: '[RÉF]', price: 190, shopId: 'shop3', fits: ['Kia Picanto', 'Hyundai i10']),
    Part(id: 'p10', categoryId: 'oil', name: 'زيت موتور 5W30 – 4L', brand: '[MARQUE]', reference: '[RÉF]', price: 95, shopId: 'shop1'),
    Part(id: 'p11', categoryId: 'oil', name: 'ليكيد رادياتور – 5L', brand: '[MARQUE]', reference: '[RÉF]', price: 32, shopId: 'shop2'),
    Part(id: 'p12', categoryId: 'lights', name: 'لامبة H7 (×2)', brand: '[MARQUE]', reference: '[RÉF]', price: 24, shopId: 'shop1'),
    Part(id: 'p13', categoryId: 'lights', name: 'فار تالي يسار', brand: '[MARQUE]', reference: '[RÉF]', price: 160, shopId: 'shop3', fits: ['Peugeot 208']),
    Part(id: 'p14', categoryId: 'tyres', name: 'عجلة 185/65 R15', brand: '[MARQUE]', reference: '[RÉF]', price: 210, shopId: 'shop3', fits: ['Peugeot 208', 'Peugeot 301', 'Volkswagen Polo', 'Renault Clio 4']),
    Part(id: 'p15', categoryId: 'tyres', name: 'عجلة 175/65 R14', brand: '[MARQUE]', reference: '[RÉF]', price: 175, shopId: 'shop3', fits: ['Kia Picanto', 'Hyundai i10']),
    Part(id: 'p16', categoryId: 'engine', name: 'كيت كوروا ديستريبيسيون', brand: '[MARQUE]', reference: '[RÉF]', price: 320, shopId: 'shop2', fits: ['Peugeot 301', 'Renault Clio 4']),
    Part(id: 'p17', categoryId: 'engine', name: 'بوجيات (×4)', brand: '[MARQUE]', reference: '[RÉF]', price: 60, shopId: 'shop1', fits: ['Peugeot 208', 'Kia Picanto', 'Hyundai i10']),
    Part(id: 'p18', categoryId: 'body', name: 'مرايا يمين', brand: '[MARQUE]', reference: '[RÉF]', price: 140, shopId: 'shop2', fits: ['Peugeot 208']),
  ];
}

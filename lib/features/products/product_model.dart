class Product {
  final int id;
  final String? docId;
  final String name;
  final String nameKm;
  final String category;
  final String categoryKm;
  final double price;
  final double? oldPrice;
  final String image;
  final String tag;
  final String tagKm;
  final String color;
  final String colorKm;
  final int stock;
  final String description;
  final String descriptionKm;

  const Product({
    required this.id,
    this.docId,
    required this.name,
    required this.nameKm,
    required this.category,
    required this.categoryKm,
    required this.price,
    this.oldPrice,
    required this.image,
    required this.tag,
    required this.tagKm,
    required this.color,
    required this.colorKm,
    required this.stock,
    required this.description,
    required this.descriptionKm,
  });

  bool get inStock => stock > 0;
  bool get isLowStock => stock > 0 && stock <= 5;

  String localizedName(String lang) => lang == 'km' ? nameKm : name;
  String localizedCategory(String lang) => lang == 'km' ? categoryKm : category;
  String localizedTag(String lang) => lang == 'km' ? tagKm : tag;
  String localizedColor(String lang) => lang == 'km' ? colorKm : color;
  String localizedDescription(String lang) =>
      lang == 'km' ? descriptionKm : description;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'nameKm': nameKm,
    'category': category,
    'categoryKm': categoryKm,
    'price': price,
    if (oldPrice != null) 'oldPrice': oldPrice,
    'image': image,
    'tag': tag,
    'tagKm': tagKm,
    'color': color,
    'colorKm': colorKm,
    'stock': stock,
    'description': description,
    'descriptionKm': descriptionKm,
  };

  factory Product.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Product(
      id: (map['id'] as num?)?.toInt() ?? 0,
      docId: docId,
      name: (map['name'] as String?) ?? '',
      nameKm: (map['nameKm'] as String?) ?? (map['name'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Bags',
      categoryKm:
          (map['categoryKm'] as String?) ??
          (map['category'] as String?) ??
          'Bags',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      oldPrice: (map['oldPrice'] as num?)?.toDouble(),
      image: (map['image'] as String?) ?? '',
      tag: (map['tag'] as String?) ?? 'New',
      tagKm: (map['tagKm'] as String?) ?? (map['tag'] as String?) ?? 'ថ្មី',
      color: (map['color'] as String?) ?? 'Black',
      colorKm:
          (map['colorKm'] as String?) ?? (map['color'] as String?) ?? 'ខ្មៅ',
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      description: (map['description'] as String?) ?? '',
      descriptionKm:
          (map['descriptionKm'] as String?) ??
          (map['description'] as String?) ??
          '',
    );
  }
}

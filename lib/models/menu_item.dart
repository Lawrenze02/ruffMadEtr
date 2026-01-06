class MenuItem {
  int id;
  String name;
  String category;
  String description;
  double price;
  bool isHot;
  bool isIced;
  bool isDecaf;
  bool isNew;
  bool isFavorite;

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.isHot = true,
    this.isIced = false,
    this.isDecaf = false,
    this.isNew = false,
    this.isFavorite = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'isHot': isHot ? 1 : 0,
      'isIced': isIced ? 1 : 0,
      'isDecaf': isDecaf ? 1 : 0,
      'isNew': isNew ? 1 : 0,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      description: map['description'],
      price: map['price'],
      isHot: map['isHot'] == 1,
      isIced: map['isIced'] == 1,
      isDecaf: map['isDecaf'] == 1,
      isNew: map['isNew'] == 1,
      isFavorite: map['isFavorite'] == 1,
    );
  }

  MenuItem copyWith({
    int? id,
    String? name,
    String? category,
    String? description,
    double? price,
    bool? isHot,
    bool? isIced,
    bool? isDecaf,
    bool? isNew,
    bool? isFavorite,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      isHot: isHot ?? this.isHot,
      isIced: isIced ?? this.isIced,
      isDecaf: isDecaf ?? this.isDecaf,
      isNew: isNew ?? this.isNew,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
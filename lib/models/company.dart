import 'package:kmksystems/Pages/AddCompanyPage.dart';

class ItemType {
  final String type;
  final String price;

  ItemType({
    required this.type,
    required this.price,
  });

  factory ItemType.fromMap(Map<String, dynamic> map) {
    return ItemType(
      type: map['type'] ?? '',
      price: map['price'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'price': price,
    };
  }
}

class Company {
  final String id;
  final String name;
  final String gstNumber;
  final List<ItemType>? itemTypes;

  Company({
    required this.id,
    required this.name,
    required this.gstNumber,
    this.itemTypes,
  });

  factory Company.fromMap(String id, Map<String, dynamic> map) {
    List<ItemType> itemTypes = [];
    if (map['itemTypes'] != null) {
      itemTypes = (map['itemTypes'] as List)
          .map((item) => ItemType.fromMap(item as Map<String, dynamic>))
          .toList();
    }

    return Company(
      id: id,
      name: map['name'] ?? '',
      gstNumber: map['gstNumber'] ?? '',
      itemTypes: itemTypes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'gstNumber': gstNumber,
      'itemTypes': itemTypes?.map((item) => item.toMap()).toList(),
    };
  }
} 
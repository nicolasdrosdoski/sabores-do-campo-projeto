import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String productName;
  final String description;
  final String category;
  final double stock;
  final double price;
  final double? priceOffer;
  final String unitOfSale; //unidade, kg, maço, bandeja (100g)
  final double quantity;
  final String imageUrl;
  final bool inStock;
  final String uid;
  final DateTime? createdAt;

  ProductModel({
    required this.productName,
    required this.description,
    required this.category,
    required this.stock,
    required this.price,
    required this.priceOffer,
    required this.unitOfSale,
    required this.quantity,
    required this.imageUrl,
    required this.inStock,
    required this.uid,
    this.createdAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> data) {
    return ProductModel(
      productName: data['productName'],
      description: data['description'],
      category: data['category'],
      stock: (data['stock'] as num).toDouble(),
      price: (data['price'] as num).toDouble(),
      priceOffer: (data['priceOffer'] as num?)?.toDouble(),
      unitOfSale: data['unitOfSale'],
      quantity: (data['quantity'] as num).toDouble(),
      imageUrl: data['imageUrl'],
      inStock: data['inStock'],
      uid: data['uid'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  static ProductModel mock() {
    return ProductModel(
      productName: 'Alface',
      description:
          'A alface (Lactuca sativa) é uma hortaliça anual ou bienal pertencente à família Asteraceae',
      category: 'Hortaliça',
      stock: 99,
      price: 2.50,
      priceOffer: 2.00,
      unitOfSale: 'Unidade',
      quantity: 5,
      imageUrl:
          'https://images.unsplash.com/photo-1515356956468-873dd257f911?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=1374',
      inStock: true,
      uid: 'ui1493j134io1j4o3',
      createdAt: DateTime.now(),
    );
  }

  static ProductModel mock2() {
    return ProductModel(
      productName: 'Banana da Terra',
      description:
          'A alface (Lactuca sativa) é uma hortaliça anual ou bienal pertencente à família Asteraceae',
      category: 'Hortaliça',
      stock: 99,
      price: 2.50,
      priceOffer: 2.00,
      unitOfSale: 'kg',
      quantity: 5,
      imageUrl:
          'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=880',
      inStock: true,
      uid: 'ui1493j134io1j4o3',
      createdAt: DateTime.now(),
    );
  }

  bool get onSale {
    if (priceOffer == null || priceOffer! <= 0) {
      return false;
    }
    return priceOffer! < price;
  }

  bool get isWeightBased =>
      unitOfSale.toLowerCase() == 'kg' || unitOfSale.toLowerCase() == 'g';
}

extension ProductModelCopyWith on ProductModel {
  ProductModel copyWith({
    String? productName,
    String? description,
    String? category,
    double? stock,
    double? price,
    double? priceOffer,
    String? unitOfSale,
    double? quantity,
    String? imageUrl,
    bool? inStock,
    String? uid,
    DateTime? createdAt,
  }) {
    return ProductModel(
      productName: productName ?? this.productName,
      description: description ?? this.description,
      category: category ?? this.category,
      stock: stock ?? this.stock,
      price: price ?? this.price,
      priceOffer: priceOffer ?? this.priceOffer,
      unitOfSale: unitOfSale ?? this.unitOfSale,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      inStock: inStock ?? this.inStock,
      uid: uid ?? this.uid,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

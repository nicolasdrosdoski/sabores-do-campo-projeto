import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sabores_do_campo/models/address_model.dart';
import 'package:sabores_do_campo/models/banner_model.dart';
import 'package:sabores_do_campo/models/order_models.dart';
import 'package:sabores_do_campo/models/product_model.dart';

class FirestoreServices {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<List<ProductModel>> getAllProducts() async {
    final querySnapshot = await _db
        .collectionGroup('products')
        .where('inStock', isEqualTo: true)
        .get();
    return querySnapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data()))
        .toList();
  }

  Future<List<ProductModel>> getOffers() async {
    final querySnapshot = await _db
        .collectionGroup('products')
        .where('priceOffer', isGreaterThan: 0)
        .limit(10)
        .get();
    return querySnapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data()))
        .toList();
  }

  Future<List<ProductModel>> getNewProducts() async {
    final querySnapshot = await _db
        .collectionGroup('products')
        .orderBy('createdAt', descending: true)
        .limit(6)
        .get();
    return querySnapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data()))
        .toList();
  }

  Future<List<BannerModel>> getBanners() async {
    final querySnapshot = await _db
        .collectionGroup('banners')
        .where('status', isEqualTo: true)
        .limit(5)
        .get();
    return querySnapshot.docs
        .map((doc) => BannerModel.fromMap(doc.data()))
        .toList();
  }

  Future<List<AddressModel>> getUserAddresses() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuário não autenticado');

    final querySnapshot = await _db
        .collection('users')
        .doc(user.uid)
        .collection('addresses')
        .get();

    return querySnapshot.docs
        .map((doc) => AddressModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> addUserAddress(AddressModel address) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuário não autenticado');

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('addresses')
        .add(address.toMap());
  }

  Future<void> createOrder(OrderModel order) async {
    await _db.collection('orders').doc(order.id).set(order.toMap());
    await _db
        .collection('users')
        .doc(order.userId)
        .collection('orders')
        .doc(order.id)
        .set({'orderRef': _db.collection('orders').doc(order.id)});
  }

  Future<void> deleteUserAddress(String addressId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuário não autenticado');

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }

  Future<List<OrderModel>> getUserOrders() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Usuário não autenticado');

    final orderRefsSnapshot = await _db
        .collection('users')
        .doc(user.uid)
        .collection('orders')
        .get();

    if (orderRefsSnapshot.docs.isEmpty) {
      return [];
    }

    final List<Future<DocumentSnapshot>> orderFutures = [];
    for (var doc in orderRefsSnapshot.docs) {
      final data = doc.data();
      if (data.containsKey('orderRef') &&
          data['orderRef'] is DocumentReference) {
        final orderRef = data['orderRef'] as DocumentReference;
        orderFutures.add(orderRef.get());
      }
    }

    final orderSnapshots = await Future.wait(orderFutures);

    final List<OrderModel> orders = orderSnapshots
        .where((snapshot) => snapshot.exists)
        .map(
          (snapshot) => OrderModel.fromMap(
            snapshot.data() as Map<String, dynamic>,
            snapshot.id,
          ),
        )
        .toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return orders;
  }
}

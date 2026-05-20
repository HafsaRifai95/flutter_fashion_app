import 'package:cloud_firestore/cloud_firestore.dart';
import 'dummy_data.dart';

Future<void> uploadProducts() async {
  final firestore = FirebaseFirestore.instance;

  for (final product in DummyData.products) {
    await firestore
        .collection('products')
        .doc(product['id'])
        .set({
          'id': product['id'],
          'name': product['name'],
          'price': product['price'],
          'image': product['image'],
          'category': product['category'],
        });
  }

  print("Upload complete");
}

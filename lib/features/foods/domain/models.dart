import 'package:cloud_firestore/cloud_firestore.dart';

class FoodProduct {
  String? documentId;
  String? foodName;
  String? foodDescription;
  String? foodCategory;
  double? actualPrice;
  double? discountedPrice;
  int? discountedPercentage;
  String? image;
  Timestamp? createdAt;
  bool? isActive;

  FoodProduct({
    this.documentId,
    this.foodName,
    this.foodDescription,
    this.foodCategory,
    this.actualPrice,
    this.discountedPrice,
    this.discountedPercentage,
    this.image,
    this.createdAt,
    this.isActive,
  });

  FoodProduct.fromMap(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    documentId = doc.id;
    foodName = data['foodName'];
    foodDescription = data['foodDescription'];
    foodCategory = data['foodCategory'];
    actualPrice = data['actualPrice']?.toDouble();
    discountedPrice = data['discountedPrice']?.toDouble();
    discountedPercentage = data['discountedPercentage'];
    image = data['image'];
    createdAt = data['createdAt'];
    isActive = data['isActive'];
  }
}

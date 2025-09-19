import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/foods/domain/models.dart';

class FoodListController extends GetxController implements GetxService {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  bool isLoading = false;
  final List<FoodProduct> foodList = [];

  fetchFoodList() async {
    isLoading = true;
    update();
    Query foodData = db.collection('food_products');
    final snapshot = await foodData.get();
    if (snapshot.docs.isNotEmpty) {
      foodList.addAll(snapshot.docs.map((doc) => FoodProduct.fromMap(doc)));
      update();
    }
    isLoading = false;
    update();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/features/foods/domain/models.dart';

class FoodListController extends GetxController implements GetxService {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  bool isLoading = true;
  final List<FoodProduct> foodList = [];
  final int limit = 10;
  int totalPage = 0;
  int currentPage = 0;
  DocumentSnapshot? lastDoc;
  bool isPaginating = false;

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await pageCount();
    await fetchFoodList();
  }

  Future<void> fetchFoodList() async {
    if (currentPage >= totalPage) return;

    if (foodList.isEmpty) {
      isLoading = true;
    } else {
      if (isPaginating) return;
      isPaginating = true;
    }
    update();

    Query foodData;
    if (lastDoc == null) {
      foodData = db.collection('food_products').limit(limit);
    } else {
      foodData = db.collection('food_products').startAfterDocument(lastDoc!).limit(limit);
    }

    final snapshot = await foodData.get();
    if (snapshot.docs.isNotEmpty) {
      lastDoc = snapshot.docs.last;
      foodList.addAll(snapshot.docs.map((doc) => FoodProduct.fromMap(doc)).toList());
      currentPage++;
    }

    isLoading = false;
    isPaginating = false;
    update();
  }

  Future<void> pageCount() async {
    final totalLength = await db.collection('food_products').count().get();
    totalPage = (totalLength.count! / limit).ceil();
    update();
  }
}

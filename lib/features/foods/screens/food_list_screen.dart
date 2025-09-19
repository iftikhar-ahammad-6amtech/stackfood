import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/features/foods/controller/food_list_controller.dart';
import 'package:stackfood_multivendor/features/foods/domain/models.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';

class FoodListScreen extends StatefulWidget {
  const FoodListScreen({super.key});

  @override
  State<FoodListScreen> createState() => _FoodListScreenState();
}

class _FoodListScreenState extends State<FoodListScreen> {
  final foodListController = Get.find<FoodListController>();

  @override
  void initState() {
    Get.find<FoodListController>().fetchFoodList();
    super.initState();
    getFoodList();
  }

  getFoodList() async {
    await foodListController.fetchFoodList();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodListController>(builder: (controller) {
      return controller.isLoading
          ? Center(
              child: CircularProgressIndicator(),
            )
          : Scaffold(
              appBar: CustomAppBarWidget(
                title: "Foods".tr,
                bgColor: Theme.of(context).primaryColor,
              ),
              body: GridView.builder(
                  padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                  itemCount: controller.foodList.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: Dimensions.radiusDefault,
                    mainAxisSpacing: Dimensions.radiusDefault,
                  ),
                  itemBuilder: (context, index) {
                    final FoodProduct food = controller.foodList[index];
                    return Card(
                      child: Image.network(food.image.toString()),
                    );
                  }),
            );
    });
  }
}

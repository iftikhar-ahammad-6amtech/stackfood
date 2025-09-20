import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/features/foods/controller/food_list_controller.dart';
import 'package:stackfood_multivendor/features/foods/domain/models.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:stackfood_multivendor/util/styles.dart';

class FoodListScreen extends StatefulWidget {
  const FoodListScreen({super.key});

  @override
  State<FoodListScreen> createState() => _FoodListScreenState();
}

class _FoodListScreenState extends State<FoodListScreen> {
  final foodListController = Get.find<FoodListController>();
 // final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    getFoodList();
  }

  getFoodList() async {
    await foodListController.pageCount();
    await foodListController.fetchFoodList();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodListController>(builder: (controller) {
      return NotificationListener<ScrollNotification>(onNotification: (ScrollNotification scrollinfo){
        if(scrollinfo.metrics.pixels==scrollinfo.metrics.maxScrollExtent){
          controller.fetchFoodList();
        }
        return false;
      },child: Scaffold(
        appBar: CustomAppBarWidget(
          title: "Foods".tr,
          bgColor: Theme.of(context).primaryColor,
        ),
        body: controller.isLoading?Center(child: CircularProgressIndicator(),):Column(
          children: [
            Expanded(
              child: GridView.builder(
                  padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                  itemCount: controller.foodList.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: Dimensions.radiusDefault,
                      mainAxisSpacing: Dimensions.radiusDefault,
                      childAspectRatio: .90
                  ),
                  itemBuilder: (context, index) {
                    final FoodProduct food = controller.foodList[index];
                    int randomNumber = Random().nextInt(5)==0?1:Random().nextInt(5);
                    return Card(
                      child: Padding(
                        padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                        child: Column(
                          children: [
                            Flexible(flex:5,child: SizedBox(width:double.infinity,child: Image.network(food.image.toString(),fit: BoxFit.cover,))),
                            SizedBox(width: Dimensions.paddingSizeDefault,),
                            Flexible(flex:1,child: Text(food.foodName.toString(),style: robotoBold.copyWith(),),),
                            Flexible(flex:1,child: Text("$randomNumber.${randomNumber+1} ⭐",style: robotoBold.copyWith(),),),
                            Flexible(flex:1,child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(food.actualPrice.toString()),
                                SizedBox(width: Dimensions.paddingSizeSmall,),
                                Text(food.discountedPrice.toString(),style: robotoMedium.copyWith(),),
                              ],),)
                          ],
                        ),
                      ),
                    );
                  }
              ),
            ),

            if (controller.isPaginating)
              Container(
                padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: CircularProgressIndicator(
                  color: Theme.of(context).primaryColor,
                ),
              ),
          ],
        ),
      ),);
    });
  }
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/features/foods/controller/food_list_controller.dart';
import 'package:stackfood_multivendor/features/foods/domain/models.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/styles.dart';

class FoodListScreen extends StatefulWidget {
  const FoodListScreen({super.key});

  @override
  State<FoodListScreen> createState() => _FoodListScreenState();
}

class _FoodListScreenState extends State<FoodListScreen> {
  final foodListController = Get.find<FoodListController>();

  @override
  void initState() {
    super.initState();
    //getFoodList();
  }

  getFoodList() async {
    await foodListController.pageCount();
    await foodListController.fetchFoodList();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FoodListController>(builder: (controller) {
      return NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollinfo) {
          if (scrollinfo.metrics.pixels == scrollinfo.metrics.maxScrollExtent) {
            controller.fetchFoodList();
          }
          return false;
        },
        child: Scaffold(
          appBar: CustomAppBarWidget(
            title: "Foods".tr,
            bgColor: Theme.of(context).primaryColor,
          ),
          body: controller.isLoading && controller.foodList.isEmpty
              ? Center(child: CircularProgressIndicator())
              : Column(children: [
                  Expanded(
                    child: GridView.builder(
                      padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                      itemCount: controller.foodList.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: Dimensions.paddingSizeSmall,
                        mainAxisSpacing: Dimensions.paddingSizeSmall,
                        childAspectRatio: 0.80,
                      ),
                      itemBuilder: (context, index) {
                        final FoodProduct food = controller.foodList[index];
                        int randomNumber = Random().nextInt(5) == 0 ? 1 : Random().nextInt(5);

                        return Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                          ),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Expanded(
                                flex: 3,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.vertical(top: Radius.circular(Dimensions.radiusDefault)),
                                    child: Image.network(
                                      food.image.toString(),
                                      fit: BoxFit.cover,
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Shimmer.fromColors(
                                          baseColor: Colors.grey[300]!,
                                          highlightColor: Colors.grey[100]!,
                                          child: Container(width: double.infinity, height: double.infinity, color: Colors.grey[300]),
                                        );
                                      },
                                    ),
                                  ),
                                )),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        food.foodName ?? '',
                                        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.black87),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 4),
                                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                        Icon(Icons.star, size: 16, color: Colors.amber),
                                        SizedBox(width: 4),
                                        Text(
                                          "$randomNumber.${randomNumber + 1}",
                                          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.black87),
                                        ),
                                      ]),
                                      SizedBox(height: 8),
                                      Text(
                                        '\$ ${food.discountedPrice?.toStringAsFixed(0) ?? ''}',
                                        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.black87),
                                      ),
                                    ]),
                              ),
                            ),
                          ]),
                        );
                      },
                    ),
                  ),
                  if (controller.isPaginating)
                    Container(
                      padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                      child: CircularProgressIndicator(
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                ]),
        ),
      );
    });
  }
}

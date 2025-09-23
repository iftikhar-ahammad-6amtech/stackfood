import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stackfood_multivendor/common/enums/data_source_enum.dart';
import 'package:stackfood_multivendor/common/models/product_model.dart';
import 'package:stackfood_multivendor/common/widgets/confirmation_dialog_widget.dart';
import 'package:stackfood_multivendor/common/widgets/product_bottom_sheet_widget.dart';
import 'package:stackfood_multivendor/features/cart/controllers/cart_controller.dart';
import 'package:stackfood_multivendor/features/cart/domain/models/cart_model.dart';
import 'package:stackfood_multivendor/features/checkout/domain/models/place_order_body_model.dart';
import 'package:stackfood_multivendor/features/product/domain/services/product_service_interface.dart';
import 'package:stackfood_multivendor/helper/price_converter.dart';
import 'package:stackfood_multivendor/helper/responsive_helper.dart';
import 'package:stackfood_multivendor/util/images.dart';

class ProductController extends GetxController implements GetxService {
  final ProductServiceInterface productServiceInterface;
  ProductController({required this.productServiceInterface});

  List<Product>? _popularProductList;
  List<Product>? get popularProductList => _popularProductList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<List<bool?>> _selectedVariations = [];
  List<List<bool?>> get selectedVariations => _selectedVariations;

  int? _quantity = 1;
  int? get quantity => _quantity;

  List<bool> _addOnActiveList = [];
  List<bool> get addOnActiveList => _addOnActiveList;

  List<int?> _addOnQtyList = [];
  List<int?> get addOnQtyList => _addOnQtyList;

  String _popularType = 'all';
  String get popularType => _popularType;

  static final List<String> _productTypeList = ['all', 'veg', 'non_veg'];
  List<String> get productTypeList => _productTypeList;

  int _cartIndex = -1;
  int get cartIndex => _cartIndex;

  int _imageIndex = 0;
  int get imageIndex => _imageIndex;

  List<bool> _collapseVariation = [];
  List<bool> get collapseVariation => _collapseVariation;

  bool _canAddToCartProduct = true;
  bool get canAddToCartProduct => _canAddToCartProduct;

  List<List<int?>> _variationsStock = [];
  List<List<int?>> get variationsStock => _variationsStock;

  Product? _product;
  Product? get product => _product;

  List<Map<String, int>> _variationQuantities = [];
  List<Map<String, int>> get variationQuantities => _variationQuantities;

  void _initializeVariationQuantities(Product? product) {
    _variationQuantities = [];
    if (product?.variations != null) {
      for (var variation in product!.variations!) {
        Map<String, int> variationMap = {};
        for (var value in variation.variationValues!) {
          variationMap[value.level!] = 1;
        }
        _variationQuantities.add(variationMap);
      }
    }
  }

  void setVariationQuantity(int variationIndex, String variationLevel, bool isIncrement) {
    if (isIncrement) {
      _variationQuantities[variationIndex][variationLevel] = (_variationQuantities[variationIndex][variationLevel] ?? 1) + 1;
    } else {
      int currentQty = _variationQuantities[variationIndex][variationLevel] ?? 1;
      if (currentQty > 1) {
        _variationQuantities[variationIndex][variationLevel] = currentQty - 1;
      }
    }
    update();
  }

  void changeCanAddToCartProduct(bool status) {
    _canAddToCartProduct = status;
  }

  Future<Product?> getProductDetails(int id, CartModel? cart, {bool isCampaign = false}) async {
    _product = null;
    _product = await productServiceInterface.getProductDetails(id: id, isCampaign: isCampaign);
    if (_product != null) {
      initData(_product, cart);
    }
    update();
    return _product;
  }

  Future<void> getPopularProductList(bool reload, String type, bool notify,
      {DataSourceEnum dataSource = DataSourceEnum.local, bool fromRecall = false}) async {
    _popularType = type;
    if (reload) {
      _popularProductList = null;
    }
    if (notify) {
      update();
    }
    if (_popularProductList == null || reload || fromRecall) {
      _popularProductList = null;

      List<Product>? popularProductList;
      if (dataSource == DataSourceEnum.local) {
        popularProductList = await productServiceInterface.getPopularProductList(type: type, source: DataSourceEnum.local);
        _preparePopularProductList(popularProductList);
        getPopularProductList(false, type, false, dataSource: DataSourceEnum.client, fromRecall: true);
      } else {
        popularProductList = await productServiceInterface.getPopularProductList(type: type, source: DataSourceEnum.client);
        _preparePopularProductList(popularProductList);
      }
    }
  }

  void _preparePopularProductList(List<Product>? popularProductList) {
    if (popularProductList != null) {
      _popularProductList = [];
      _popularProductList!.addAll(popularProductList);
    }
    update();
  }

  void showBottomLoader() {
    _isLoading = true;
    update();
  }

  void setImageIndex(int index, bool notify) {
    _imageIndex = index;
    if (notify) {
      update();
    }
  }

  void initData(Product? product, CartModel? cart) {
    _canAddToCartProduct = true;
    _selectedVariations = [];
    _variationsStock = [];
    _addOnQtyList = [];
    _addOnActiveList = [];
    _collapseVariation = [];
    _initializeVariationQuantities(product);
    loadVariationQuantitiesFromPrefs(product?.id);
    _loadVariationQuantitiesFromPrefs(product?.id);
    if (cart != null) {
      _quantity = cart.quantity;
      _selectedVariations.addAll(cart.variations!);
      _variationsStock = productServiceInterface.initializeVariationsStock(product!.variations);
      _addOnActiveList = productServiceInterface.initializeCartAddonActiveList(product, cart.addOnIds);
      _addOnQtyList = productServiceInterface.initializeCartAddonQuantityList(product, cart.addOnIds);
      _collapseVariation = productServiceInterface.initializeCollapseVariation(product.variations);
    } else {
      _quantity = 1;
      _selectedVariations = productServiceInterface.initializeSelectedVariation(product!.variations);
      _variationsStock = productServiceInterface.initializeVariationsStock(product.variations);
      _collapseVariation = productServiceInterface.initializeCollapseVariation(product.variations);
      _addOnActiveList = productServiceInterface.initializeAddonActiveList(product.addOns);
      _addOnQtyList = productServiceInterface.initializeAddonQuantityList(product.addOns);
    }
    setExistInCartForBottomSheet(product, selectedVariations);
  }

  Future<void> saveVariationQuantitiesToPrefs(int? productId) async {
    if (productId == null) return;

    final prefs = await SharedPreferences.getInstance();
    String key = _generateVariationKey(productId);

    Map<String, dynamic> dataToSave = {};

    for (int i = 0; i < _selectedVariations.length; i++) {
      Map<String, int> selectedVariationsForThisGroup = {};

      for (int j = 0; j < _selectedVariations[i].length; j++) {
        if (_selectedVariations[i][j] == true) {
          String variationLevel = _product?.variations?[i].variationValues?[j].level ?? '';
          if (variationLevel.isNotEmpty) {
            selectedVariationsForThisGroup[variationLevel] = _variationQuantities[i][variationLevel] ?? 1;
          }
        }
      }

      if (selectedVariationsForThisGroup.isNotEmpty) {
        dataToSave['variation_$i'] = selectedVariationsForThisGroup;
      }
    }

    await prefs.setString(key, jsonEncode(dataToSave));

    dataToSave.forEach((key, value) {});
  }

  Future<void> loadVariationQuantitiesFromPrefs(int? productId) async {
    if (productId == null) return;

    final prefs = await SharedPreferences.getInstance();
    String key = 'variation_quantities_$productId';

    String? savedData = prefs.getString(key);
    if (savedData != null) {
      Map<String, dynamic> decodedData = jsonDecode(savedData);

      for (int i = 0; i < _variationQuantities.length; i++) {
        String variationKey = 'variation_$i';
        if (decodedData.containsKey(variationKey)) {
          Map<String, int> savedVariations = Map<String, int>.from(decodedData[variationKey]);

          savedVariations.forEach((level, quantity) {
            _variationQuantities[i][level] = quantity;
          });
        }
      }
      update();
    }
  }

  Future<Map<String, int>> getLocalVariationQuantitiesForDisplay(int? productId, List<List<bool?>> selectedVariations, Product? product) async {
    if (productId == null) return {};

    final prefs = await SharedPreferences.getInstance();
    String key = _generateVariationKeyForDisplay(productId, selectedVariations, product);

    String? savedData = prefs.getString(key);
    if (savedData != null) {
      Map<String, dynamic> decodedData = jsonDecode(savedData);
      Map<String, int> quantities = {};

      decodedData.forEach((key, value) {
        if (key.startsWith('variation_')) {
          Map<String, int> variationQuantities = Map<String, int>.from(value);
          quantities.addAll(variationQuantities);
        }
      });

      return quantities;
    } else {}
    return {};
  }

  String _generateVariationKeyForDisplay(int? productId, List<List<bool?>> selectedVariations, Product? product) {
    if (productId == null || product?.variations == null) return '';

    List<String> selectedVariationsList = [];
    for (int i = 0; i < selectedVariations.length; i++) {
      for (int j = 0; j < selectedVariations[i].length; j++) {
        if (selectedVariations[i][j] == true) {
          String variationLevel = product!.variations![i].variationValues![j].level ?? '';
          if (variationLevel.isNotEmpty) {
            selectedVariationsList.add('${i}_$variationLevel');
          }
        }
      }
    }

    selectedVariationsList.sort();
    return 'variation_quantities_${productId}_${selectedVariationsList.join('_')}';
  }

  Future<void> deleteLocalVariationQuantities(int? productId, List<List<bool?>> selectedVariations, Product? product) async {
    if (productId == null) return;

    final prefs = await SharedPreferences.getInstance();
    String key = _generateVariationKeyForDisplay(productId, selectedVariations, product);

    await prefs.remove(key);
  }

  Future<void> _loadVariationQuantitiesFromPrefs(int? productId) async {
    if (productId == null) return;

    final prefs = await SharedPreferences.getInstance();
    String key = 'variation_quantities_$productId';

    String? savedData = prefs.getString(key);
    if (savedData != null) {
      Map<String, dynamic> decodedData = jsonDecode(savedData);

      for (int i = 0; i < _variationQuantities.length; i++) {
        String variationKey = 'variation_$i';
        if (decodedData.containsKey(variationKey)) {
          _variationQuantities[i] = Map<String, int>.from(decodedData[variationKey]);
        }
      }
      update();
    }
  }

  String _generateVariationKey(int? productId) {
    if (productId == null) return '';

    List<String> selectedVariations = [];
    for (int i = 0; i < _selectedVariations.length; i++) {
      for (int j = 0; j < _selectedVariations[i].length; j++) {
        if (_selectedVariations[i][j] == true) {
          String variationLevel = _product?.variations?[i].variationValues?[j].level ?? '';
          if (variationLevel.isNotEmpty) {
            selectedVariations.add('${i}_$variationLevel');
          }
        }
      }
    }

    selectedVariations.sort();
    return 'variation_quantities_${productId}_${selectedVariations.join('_')}';
  }

  String? checkOutOfStockVariationSelected(List<Variation>? variations) {
    for (int i = 0; i < _selectedVariations.length; i++) {
      for (int j = 0; j < _selectedVariations[i].length; j++) {
        if (_selectedVariations[i][j]!) {
          if (variations![i].variationValues![j].currentStock != null &&
              variations[i].variationValues![j].currentStock! <= 0 &&
              variations[i].variationValues![j].stockType != 'unlimited') {
            return '${variations[i].variationValues![j].level} ${'variation_is_out_of_stock'.tr}';
          }
        }
      }
    }
    return null;
  }

  int selectedVariationLength(List<List<bool?>> selectedVariations, int index) {
    return productServiceInterface.selectedVariationLength(selectedVariations, index);
  }

  int setExistInCart(Product product, {bool notify = true}) {
    _cartIndex = Get.find<CartController>().isExistInCart(product.id, null);
    if (_cartIndex != -1) {
      _quantity = Get.find<CartController>().cartList[_cartIndex].quantity;
      _addOnActiveList = productServiceInterface.initializeCartAddonActiveList(product, Get.find<CartController>().cartList[_cartIndex].addOnIds!);
      _addOnQtyList = productServiceInterface.initializeCartAddonQuantityList(product, Get.find<CartController>().cartList[_cartIndex].addOnIds!);
    }
    return _cartIndex;
  }

  int setExistInCartForBottomSheet(Product product, List<List<bool?>>? selectedVariations, {bool notify = true}) {
    _cartIndex = productServiceInterface.isExistInCartForBottomSheet(Get.find<CartController>().cartList, product.id, null, selectedVariations);
    if (_cartIndex != -1) {
      _quantity = Get.find<CartController>().cartList[_cartIndex].quantity;
      _addOnActiveList = productServiceInterface.initializeCartAddonActiveList(product, Get.find<CartController>().cartList[_cartIndex].addOnIds!);
      _addOnQtyList = productServiceInterface.initializeCartAddonQuantityList(product, Get.find<CartController>().cartList[_cartIndex].addOnIds!);
    } else {
      _quantity = 1;
    }
    return _cartIndex;
  }

  void setAddOnQuantity(bool isIncrement, int index, String? stockType, int? addonStock) {
    _addOnQtyList[index] = productServiceInterface.setAddonQuantity(_addOnQtyList[index]!, isIncrement, stockType, addonStock);
    update();
  }

  void setQuantity(bool isIncrement, int? cartQuantityLimit, String? stockType, int? itemStock, bool isCampaign) {
    _quantity = productServiceInterface.setQuantity(
        isIncrement, cartQuantityLimit, _quantity!, _selectedVariations, _variationsStock, stockType, itemStock, isCampaign);
    update();
  }

  void setCartVariationIndex(int index, int i, Product? product, bool isMultiSelect) {
    _selectedVariations = productServiceInterface.setCartVariationIndex(index, i, product!.variations, isMultiSelect, _selectedVariations);
    update();
  }

  void addAddOn(bool isAdd, int index, String? stockType, int? stock) {
    if (stock != null && (stock > 0 && stockType != 'unlimited') || (stockType == 'unlimited')) {
      _addOnActiveList[index] = isAdd;
    } /* else {
      // showCustomSnackBar('addon_out_of_stock'.tr, showToaster: true);
    }*/
    update();
  }

  void showMoreSpecificSection(int index) {
    _collapseVariation[index] = !_collapseVariation[index];
    update();
  }

  void productDirectlyAddToCart(Product? product, BuildContext context, {bool inStore = false, bool isCampaign = false}) {
    if (product!.variations == null || (product.variations != null && product.variations!.isEmpty)) {
      double price = product.price!;
      double discount = product.discount!;
      double discountPrice = PriceConverter.convertWithDiscount(price, discount, product.discountType)!;

      CartModel cartModel = CartModel(
        null,
        price,
        discountPrice,
        (price - discountPrice),
        1,
        [],
        [],
        false,
        product,
        [],
        product.cartQuantityLimit,
        [],
      );

      OnlineCart onlineCart = OnlineCart(
        null,
        isCampaign ? null : product.id,
        isCampaign ? product.id : null,
        discountPrice.toString(),
        [],
        1,
        [],
        [],
        [],
        'Food',
      );

      setExistInCart(product);

      if (Get.find<CartController>().existAnotherRestaurantProduct(cartModel.product!.restaurantId)) {
        Get.dialog(
            ConfirmationDialogWidget(
              icon: Images.warning,
              title: 'are_you_sure_to_reset'.tr,
              description: 'if_you_continue'.tr,
              onYesPressed: () {
                Get.find<CartController>().clearCartOnline().then((success) async {
                  if (success) {
                    Get.back();
                    await Get.find<CartController>().addToCartOnline(onlineCart, fromDirectlyAdd: true);
                  }
                });
              },
            ),
            barrierDismissible: false);
      } else {
        Get.find<CartController>().addToCartOnline(onlineCart, fromDirectlyAdd: true);
      }
    } else {
      ResponsiveHelper.isMobile(context)
          ? Get.bottomSheet(
              ProductBottomSheetWidget(product: product, isCampaign: false),
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
            )
          : Get.dialog(
              Dialog(child: ProductBottomSheetWidget(product: product, isCampaign: false)),
            );
    }
  }
}

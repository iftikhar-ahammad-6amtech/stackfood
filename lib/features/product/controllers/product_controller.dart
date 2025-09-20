import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  final List<String> variationType = ['Small', 'Medium', 'Large'];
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

  List<String> variationQuantityList = [];

  int quantitySmall = 0;
  int quantityMedium = 0;
  int quantityLarge = 0;

  Map<String, Map<String, int>> productQuantities = {};

  Future<void> setVariationQuantity({
    required String type,
    required bool isIncrement,
    required productId,
    required categoryId,
    List<List<bool?>>? selectedVariations,
  }) async {
    String key = _generateProductVariationKey(productId, categoryId, selectedVariations ?? _selectedVariations);

    if (!productQuantities.containsKey(key)) {
      productQuantities[key] = {'small': 0, 'medium': 0, 'large': 0};
    }

    Map<String, int> quantities = Map<String, int>.from(productQuantities[key]!);

    if (isIncrement) {
      if (type.toLowerCase() == variationType[0].toLowerCase()) {
        quantities['small'] = quantities['small']! + 1;
      } else if (type.toLowerCase() == variationType[1].toLowerCase()) {
        quantities['medium'] = quantities['medium']! + 1;
      } else if (type.toLowerCase() == variationType[2].toLowerCase()) {
        quantities['large'] = quantities['large']! + 1;
      }
    } else {
      if (type.toLowerCase() == variationType[0].toLowerCase()) {
        if (quantities['small']! > 0) {
          quantities['small'] = quantities['small']! - 1;
        }
      } else if (type.toLowerCase() == variationType[1].toLowerCase()) {
        if (quantities['medium']! > 0) {
          quantities['medium'] = quantities['medium']! - 1;
        }
      } else if (type.toLowerCase() == variationType[2].toLowerCase()) {
        if (quantities['large']! > 0) {
          quantities['large'] = quantities['large']! - 1;
        }
      }
    }

    productQuantities[key] = quantities;

    await productServiceInterface.setVariationQuantity(
      productId: productId,
      categoryId: categoryId,
      qtySmall: quantities['small']!,
      qtyMedium: quantities['medium']!,
      qtyLarge: quantities['large']!,
    );
    update();
  }

  Future<void> getVariationQuantity({required int productId, required int categoryId}) async {
    String key = "${productId}_$categoryId";
    variationQuantityList = await productServiceInterface.getVariationQuantity(productId: productId, categoryId: categoryId);

    if (variationQuantityList.isEmpty) {
      productQuantities[key] = {'small': 0, 'medium': 0, 'large': 0};
      quantitySmall = 0;
      quantityMedium = 0;
      quantityLarge = 0;
    } else {
      productQuantities[key] = {
        'small': int.parse(variationQuantityList[0]),
        'medium': int.parse(variationQuantityList[1]),
        'large': int.parse(variationQuantityList[2])
      };

      quantitySmall = productQuantities[key]!['small']!;
      quantityMedium = productQuantities[key]!['medium']!;
      quantityLarge = productQuantities[key]!['large']!;
    }
    update();
  }

  Map<String, int> getProductVariationQuantities(int productId, int categoryId, [List<List<bool?>>? variations]) {
    String key = _generateProductVariationKey(productId, categoryId, variations ?? _selectedVariations);

    if (!productQuantities.containsKey(key)) {
      productQuantities[key] = {'small': 0, 'medium': 0, 'large': 0};
    }

    return Map<String, int>.from(productQuantities[key]!);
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

  void setCartVariationIndex(int index, int i, Product? product, bool isMultiSelect) {
    bool wasSelected = _selectedVariations[index][i] ?? false;

    _selectedVariations = productServiceInterface.setCartVariationIndex(index, i, product!.variations, isMultiSelect, _selectedVariations);

    bool isNowSelected = _selectedVariations[index][i] ?? false;

    if (wasSelected != isNowSelected) {
      _cartIndex = -1;
    }

    if (wasSelected && !isNowSelected && product.variations![index].name!.toLowerCase().contains('size')) {
      String variationType = product.variations![index].variationValues![i].level!.trim();

      String currentKey = _generateProductVariationKey(product.id ?? 0, product.categoryId ?? 0, _selectedVariations);

      if (!productQuantities.containsKey(currentKey)) {
        productQuantities[currentKey] = {'small': 0, 'medium': 0, 'large': 0};
      }

      Map<String, int> quantities = Map<String, int>.from(productQuantities[currentKey]!);

      if (variationType.toLowerCase() == "small") {
        quantities['small'] = 0;
      } else if (variationType.toLowerCase() == "medium") {
        quantities['medium'] = 0;
      } else if (variationType.toLowerCase() == "large") {
        quantities['large'] = 0;
      }

      productQuantities[currentKey] = quantities;

      productServiceInterface.setVariationQuantity(
        productId: product.id ?? 0,
        categoryId: product.categoryId ?? 0,
        qtySmall: quantities['small']!,
        qtyMedium: quantities['medium']!,
        qtyLarge: quantities['large']!,
      );
    }

    update();
  }

  String _generateProductVariationKey(int productId, int categoryId, List<List<bool?>>? variations) {
    if (variations == null || variations.isEmpty) {
      return "${productId}_${categoryId}_default";
    }

    String variationHash = '';
    for (int i = 0; i < variations.length; i++) {
      variationHash += 'v${i}_';
      for (int j = 0; j < variations[i].length; j++) {
        if (variations[i][j] == true) {
          variationHash += '${j}_';
        }
      }
      variationHash += '|';
    }

    return "${productId}_${categoryId}_$variationHash";
  }

  void quantitiesForCurrentProduct(int productId, int categoryId) {
    Map<String, int> quantities = getProductVariationQuantities(productId, categoryId);
    quantitySmall = quantities['small']!;
    quantityMedium = quantities['medium']!;
    quantityLarge = quantities['large']!;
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

  void resetUnselectedVariationQuantities(Product product) {
    String currentKey = _generateProductVariationKey(product.id ?? 0, product.categoryId ?? 0, selectedVariations);

    if (!productQuantities.containsKey(currentKey)) {
      productQuantities[currentKey] = {'small': 0, 'medium': 0, 'large': 0};
    }

    Map<String, int> quantities = Map<String, int>.from(productQuantities[currentKey]!);
    bool needsUpdate = false;

    if (product.variations != null) {
      for (int index = 0; index < product.variations!.length; index++) {
        if (product.variations![index].name!.toLowerCase().contains('size')) {
          for (int i = 0; i < product.variations![index].variationValues!.length; i++) {
            if (index < selectedVariations.length && i < selectedVariations[index].length && selectedVariations[index][i] != true) {
              String variationType = product.variations![index].variationValues![i].level!.trim().toLowerCase();

              if (variationType == 'small' && quantities['small']! > 0) {
                quantities['small'] = 0;
                needsUpdate = true;
              } else if (variationType == 'medium' && quantities['medium']! > 0) {
                quantities['medium'] = 0;
                needsUpdate = true;
              } else if (variationType == 'large' && quantities['large']! > 0) {
                quantities['large'] = 0;
                needsUpdate = true;
              }
            }
          }
        }
      }
    }

    if (needsUpdate) {
      productQuantities[currentKey] = quantities;

      quantitySmall = quantities['small']!;
      quantityMedium = quantities['medium']!;
      quantityLarge = quantities['large']!;

      productServiceInterface.setVariationQuantity(
        productId: product.id ?? 0,
        categoryId: product.categoryId ?? 0,
        qtySmall: quantities['small']!,
        qtyMedium: quantities['medium']!,
        qtyLarge: quantities['large']!,
      );
      update();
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
    _cartIndex = -1;
    if (selectedVariations != null) {
      for (int i = 0; i < Get.find<CartController>().cartList.length; i++) {
        CartModel cartItem = Get.find<CartController>().cartList[i];
        if (cartItem.product!.id == product.id && _areVariationsExactlyEqual(cartItem.variations!, selectedVariations)) {
          _cartIndex = i;
          break;
        }
      }
    }

    if (_cartIndex != -1) {
      _quantity = Get.find<CartController>().cartList[_cartIndex].quantity;
      _addOnActiveList = productServiceInterface.initializeCartAddonActiveList(product, Get.find<CartController>().cartList[_cartIndex].addOnIds!);
      _addOnQtyList = productServiceInterface.initializeCartAddonQuantityList(product, Get.find<CartController>().cartList[_cartIndex].addOnIds!);
    } else {
      _quantity = 1;
    }
    return _cartIndex;
  }

  bool _areVariationsExactlyEqual(List<List<bool?>> variations1, List<List<bool?>> variations2) {
    if (variations1.length != variations2.length) return false;

    for (int i = 0; i < variations1.length; i++) {
      if (variations1[i].length != variations2[i].length) return false;
      for (int j = 0; j < variations1[i].length; j++) {
        if (variations1[i][j] != variations2[i][j]) return false;
      }
    }
    return true;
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

  void addAddOn(bool isAdd, int index, String? stockType, int? stock) {
    if (stock != null && (stock > 0 && stockType != 'unlimited') || (stockType == 'unlimited')) {
      _addOnActiveList[index] = isAdd;
    }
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

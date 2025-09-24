import 'package:flutter/material.dart';
import 'package:flutter_sslcommerz/model/SSLCSdkType.dart';
import 'package:flutter_sslcommerz/model/SSLCommerzInitialization.dart';
import 'package:flutter_sslcommerz/model/SSLCurrencyType.dart';
import 'package:flutter_sslcommerz/sslcommerz.dart';
import 'package:stackfood_multivendor/common/widgets/custom_app_bar_widget.dart';
import 'package:stackfood_multivendor/common/widgets/custom_snackbar_widget.dart';
import 'package:stackfood_multivendor/util/dimensions.dart';
import 'package:stackfood_multivendor/util/images.dart';
import 'package:stackfood_multivendor/util/styles.dart';

class SSLPaymentGatewayScreen extends StatefulWidget {
  const SSLPaymentGatewayScreen({super.key});

  @override
  State<SSLPaymentGatewayScreen> createState() => _SSLPaymentGatewayScreenState();
}

class _SSLPaymentGatewayScreenState extends State<SSLPaymentGatewayScreen> {
  double totalPrice = 1.0;

  void sslCommerzPayment() async {
    Sslcommerz sslcommerz = Sslcommerz(
      initializer: SSLCommerzInitialization(
        multi_card_name: "visa,master,bkash",
        currency: SSLCurrencyType.BDT,
        product_category: "Digital Product",
        sdkType: SSLCSdkType.TESTBOX,
        store_id: "9pmte68d133d6d9c03",
        store_passwd: "9pmte68d133d6d9c03@ssl",
        total_amount: totalPrice,
        tran_id: "TestTRX001",
      ),
    );

    final response = await sslcommerz.payNow();

    if (response.status == 'VALID') {
      showCustomSnackBar('Payment completed! TRX ID: ${response.tranId}');
    }

    if (response.status == 'Closed') {
      showCustomSnackBar('Payment was closed');
    }

    if (response.status == 'FAILED') {
      showCustomSnackBar('Payment failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: 'SSLCommerz Payment',bgColor: Theme.of(context).primaryColor),
      body: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

            Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
                border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: 0.3)),
                boxShadow: [BoxShadow(color: Theme.of(context).hintColor.withValues(alpha: 0.1), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, 3))],
              ),
              child: Column(children: [

                  Image.asset(Images.sslCommerze, height: 60, width: 60),
                  const SizedBox(height: 20),

                  Text('SSLCommerz Payment', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeOverLarge)),

                ]),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(onPressed: sslCommerzPayment, style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall)),
                ),
                child: Text(
                  'Pay with SSLCommerz',
                  style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ),

          ]),
      ),
    );
  }
}
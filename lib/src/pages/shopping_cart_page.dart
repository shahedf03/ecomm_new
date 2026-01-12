import 'package:flutter/material.dart';
import 'package:flutter_ecommerce_app/src/model/data.dart';
import 'package:flutter_ecommerce_app/src/model/product.dart';
import 'package:flutter_ecommerce_app/src/themes/light_color.dart';
import 'package:flutter_ecommerce_app/src/themes/theme.dart';
import 'package:flutter_ecommerce_app/src/widgets/title_text.dart';
import 'package:sentient_ui/sentient_ui.dart';

class ShoppingCartPage extends StatelessWidget {
  const ShoppingCartPage({required Key key}) : super(key: key);

  Widget _cartItems() {
    return Column(children: AppData.cartList.map((x) => _item(x)).toList());
  }

  Widget _item(Product model) {
    return Container(
      height: 80,
      child: Row(
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1.2,
            child: Stack(
              children: <Widget>[
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    height: 70,
                    width: 70,
                    child: Stack(
                      children: <Widget>[
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: Container(
                            decoration: BoxDecoration(
                                color: LightColor.lightGrey,
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: -20,
                  bottom: -20,
                  child: Image.asset(
                    model.image!,
                    height: 120,
                    width: 100,
                  ),
                )
              ],
            ),
          ),
          Expanded(
              child: ListTile(
                  title: SentientText(
                    (model.name!),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Row(
                    children: <Widget>[
                      SentientText(
                        '\$ ',
                        style: TextStyle(
                          color: LightColor.red,
                          fontSize: 12,
                        ),
                      ),
                      SentientText(
                        model.price.toString(),
                        style: TextStyle(
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  trailing: Container(
                    width: 35,
                    height: 35,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: LightColor.lightGrey.withAlpha(150),
                        borderRadius: BorderRadius.circular(10)),
                    child: SentientText(
                      'x${model.id}',
                      style: TextStyle(
                        fontSize: 12,
                      ),
                    ),
                  )))
        ],
      ),
    );
  }

  Widget _price() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        SentientText(
          '${AppData.cartList.length} Items',
          style: TextStyle(
            color: LightColor.grey,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        SentientText(
          '\$${getPrice()}',
          style: TextStyle(
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget _submitButton(BuildContext context) {
    // return TextButton(
    //   onPressed: () {},
    //   style: ButtonStyle(
    //     shape: MaterialStateProperty.all(
    //       RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    //     ),
    //     backgroundColor: MaterialStateProperty.all<Color>(LightColor.orange),
    //   ),
    //   child: Container(
    //     alignment: Alignment.center,
    //     padding: EdgeInsets.symmetric(vertical: 4),
    //     width: AppTheme.fullWidth(context) * .75,
    //     child: SentientText(
    //       'Next',
    //       style: TextStyle(
    //         color: LightColor.background,
    //         fontWeight: FontWeight.w500,
    //       ),
    //     ),
    //   ),
    // );
    return SentientTextButton(child: Container(
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(vertical: 4),
      width: AppTheme.fullWidth(context) * .75,
      child: SentientText(
        'Next',
        style: TextStyle(
          color: LightColor.background,
          fontWeight: FontWeight.w500,
        ),
      ),
    ));
  }

  double getPrice() {
    double price = 0;
    AppData.cartList.forEach((x) {
      price += (x.price ?? 0) * (x.id ?? 0);
    });
    return price;
  }

  @override
  Widget build(BuildContext context) {
    return SentientScaffold(body: Container(
      padding: AppTheme.padding,
      child: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            _cartItems(),
            Divider(
              thickness: 1,
              height: 70,
            ),
            _price(),
            SizedBox(height: 30),
            _submitButton(context),
          ],
        ),
      ),
    ),);
  }
}

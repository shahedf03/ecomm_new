import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:sentient_ui/sentient_ui.dart';
import '../model/data.dart';
import '../themes/light_color.dart';
import '../themes/theme.dart';
import '../widgets/extentions.dart';
import '../widgets/product_card.dart';
import '../widgets/product_icon.dart';

class MyHomePage extends StatefulWidget {
  MyHomePage({required Key key, this.title}) : super(key: key);

  final String? title;

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Widget _icon(IconData icon, {Color color = LightColor.lightGrey}) {
    return Container(

      decoration: BoxDecoration( borderRadius: BorderRadius.all(Radius.circular(13)),
          color: Theme.of(context).colorScheme.background,
          boxShadow: AppTheme.shadow),
      child: Icon(
        icon,
        color: color,
      ),
    ).ripple(() {}, borderRadius: BorderRadius.all(Radius.circular(13)));
  }

  Widget _categoryWidget() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      width: AppTheme.fullWidth(context),
      height:100,

      child: ListView(
        scrollDirection: Axis.horizontal,
        children: AppData.categoryList
            .map(
              (category) => ProductIcon(
                model: category,
                onSelected: (model) {
                  setState(() {
                    AppData.categoryList.forEach((item) {
                      item.isSelected = false;
                    });
                    model.isSelected = true;
                  });
                },
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _productWidget() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      width: AppTheme.fullWidth(context)*.8,
      height: AppTheme.fullHeight(context) * .4,
      child:GridView(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 1,
            childAspectRatio: 4 / 3,
            mainAxisSpacing: 30,
            crossAxisSpacing: 20),
        padding: EdgeInsets.only(left: 20),
        scrollDirection: Axis.horizontal,
        children: AppData.productList
            .map(
              (product) => ProductCard(
                product: product,
                onSelected: (model) {
                  setState(() {
                    AppData.productList.forEach((item) {
                      item.isSelected = false;
                    });
                    model.isSelected = true;
                  });
                },
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _search() {
    return Container(
      // margin: AppTheme.padding,
      child: Row(
        children: <Widget>[
          Container(
            padding: EdgeInsets.zero,
            margin: EdgeInsets.zero,
            width: AppTheme.fullWidth(context) * .85,
            height: 55,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: LightColor.lightGrey.withAlpha(100),
                borderRadius: BorderRadius.all(Radius.circular(10))),
            child: SentientTextField(
              // decoration: InputDecoration(
              //     border: InputBorder.none,
              //     hintText: "Search Products",
              //     hintStyle: TextStyle(fontSize: 12),
              //     contentPadding:
              //         EdgeInsets.only(left: 10, right: 10, bottom: 0, top: 5),
              //     prefixIcon: Icon(Icons.search, color: Colors.black54)),
            ),
          ),
          SizedBox(width: 10),
          _icon(Icons.filter_list, color:Colors.black54)
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SentientScaffold(
      // backgroundColor: Colors.black54,
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            _search(),
            _categoryWidget(),
            _productWidget(),
          ],
        ),
      ),
    );
  }
}

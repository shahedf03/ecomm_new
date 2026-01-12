import 'package:flutter/material.dart';
import 'package:flutter_ecommerce_app/src/config/route.dart';
import 'package:flutter_ecommerce_app/src/pages/mainPage.dart';
import 'package:flutter_ecommerce_app/src/pages/product_detail.dart';
import 'package:flutter_ecommerce_app/src/widgets/customRoute.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sentient_ui/sentient_ui.dart';

import 'src/themes/theme.dart';

Future <void> main() async {

  WidgetsFlutterBinding.ensureInitialized();
  final sentientEngine=SentientEngine();
  await sentientEngine.initialize();

  runApp(MyApp(sentientEngine: sentientEngine));

}

class MyApp extends StatelessWidget {
  final SentientEngine sentientEngine;
  const MyApp({Key? key, required this.sentientEngine}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return MultiProvider(providers: [
      ChangeNotifierProvider.value(value: sentientEngine),
      ChangeNotifierProvider.value(value:sentientEngine.stateManager ),
      ChangeNotifierProvider.value(value:sentientEngine.adaptationManager ),
    ],
   child: MaterialApp(
        title: 'E-Commerce ',
        theme: AppTheme.lightTheme.copyWith(
          textTheme: GoogleFonts.mulishTextTheme(
            Theme.of(context).textTheme,
          ),
        ),
        debugShowCheckedModeBanner: false,
        routes: Routes.getRoute(),
        onGenerateRoute: (RouteSettings settings) {
          if (settings.name!.contains('detail')) {
            return CustomRoute<bool>(
                builder: (BuildContext context) => ProductDetailPage(key: Key('ProductDetailPage',), settings: settings,));
          } else {
            return CustomRoute<bool>(
                builder: (BuildContext context) => MainPage(key: Key('MainPage',),  ));
          }
        },
        initialRoute: "MainPage",
      ),
 );
  }
}

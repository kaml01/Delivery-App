import 'package:crm_flutter/Routes/RoutesName.dart';
import 'package:crm_flutter/ui/Dashboard.dart';
import 'package:crm_flutter/ui/DeliveryAssign.dart';
import 'package:crm_flutter/ui/DeliveryData.dart';
import 'package:crm_flutter/ui/LoginScreen.dart';
import 'package:flutter/material.dart';

class Routes{
  static MaterialPageRoute generateRoute(RouteSettings routesettings){
    switch(routesettings.name){
      case RoutesName.splashscreen:
        return MaterialPageRoute(builder:(BuildContext context) => LoginScreen());
      case RoutesName.loginscreen:
        return MaterialPageRoute(builder:(BuildContext context) => LoginScreen());
      case RoutesName.dashboard:
        return MaterialPageRoute(builder:(BuildContext context) => Dashboard());
      case RoutesName.deliveryassign:
        return MaterialPageRoute(builder:(BuildContext context) => DeliveryAssign());
      case RoutesName.deliverydetails:
        return MaterialPageRoute(builder:(BuildContext context) => DeliveryData());
      default:
        return MaterialPageRoute(builder: (_){
          return const Scaffold(
            body: Center(
              child: Text("No Route"),
            ),
          );
        });

    }
  }
}
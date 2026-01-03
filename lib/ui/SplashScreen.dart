import 'dart:async';
import 'package:crm_flutter/Routes/RoutesName.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

import '../Helper/UserPreferences.dart';

class SplashScreen extends StatefulWidget {
  var prefs;
  @override
  State<StatefulWidget> createState() {
    return SplashScreenState();
  }
}

class SplashScreenState extends State<SplashScreen> {

  bool _visible = true;

  @override
  void initState() {
   super.initState();
    nextscreen();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child:AnimatedOpacity(
          opacity: _visible ? 1.0 : 0.0,
          duration: Duration(milliseconds: 500),
          child: Container(
            child: Image.asset('assets/Images/logo.png', height: 200, width: 200),
          ),
        )
      ),
    );
  }

  void nextscreen() async{

    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("intenet",true);

    if(prefs.getInt('userId')!=0 && prefs.getInt('userId')!=null){

      Timer(
          Duration(seconds: 3),
              () => Navigator.pushNamed(context,RoutesName.dashboard));

    }else{

      Timer(
          Duration(seconds: 3),
              () => Navigator.pushNamed(context,RoutesName.loginscreen));

    }

  }

}



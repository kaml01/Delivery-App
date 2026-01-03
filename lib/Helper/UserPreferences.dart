import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Model/User.dart';

class Userpreferences with ChangeNotifier{

    Future<bool> saveUser(User user) async{

      final SharedPreferences prefs = await SharedPreferences.getInstance();

      prefs.setInt('userId', user.id);
      prefs.setString('personName', user.PersonName.toString());
      notifyListeners();
      return true;
    }

    Future<User> getUser() async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      int? userId = prefs.getInt("userId");
      String? name = prefs.getString("personName");

      return User(id: userId!.toInt(), PersonName: name);
    }

    void removeUser() async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      prefs.remove("userId");
      prefs.remove("personName");

    }


}



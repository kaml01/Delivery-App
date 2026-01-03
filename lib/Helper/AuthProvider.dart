import 'package:crm_flutter/Helper/UserPreferences.dart';
import 'package:crm_flutter/Model/ItemList.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:crm_flutter/Api/Common.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../Model/OrderList.dart';
import '../Model/User.dart';
import 'dart:convert';
import 'dart:async';

class AuthProvider extends ChangeNotifier{

  User? _user;
  User? get user => _user;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  int get delivered => _delivered;
  int get pending => _pending;
  int get cancel => _cancel;
  List<ItemList> itemList = [];
  int _delivered = 0;
  int _pending = 0;
  int _cancel = 0;
  List<OrderList> orders = [];
  int _count =0;
  int get count => _count;
  List<OrderList> filteredShops=[];

  Future<Map<String, dynamic>> login(String username, String password) async {

    var result;
    _isLoading = true;
    notifyListeners();

    try{

      var response = await http.post(Uri.parse(Common.login+'?user=$username&password=$password'));

      User user = User.fromJson(json.decode(response.body));
      Userpreferences().saveUser(user);
      notifyListeners();

      if (user.id > 0) {

        result = {'status': true, 'message': 'Success', 'user': user};

      } else {

        result = {'status': false, 'message': 'Wrong Credentials', 'user': user};

      }
      _isLoading = false;
      notifyListeners();

    }catch(e){

      Fluttertoast.showToast(
          msg: "exception $e",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0);

      _isLoading = false;
      notifyListeners();

    }

    return result;

  }

  // Future<Map<String, dynamic>> getdeliverydata(context) async {
  //
  //   _setLoading(true);
  //
  //   var result;
  //   final userPreferences = Provider.of<Userpreferences>(context, listen: false);
  //   _user = await userPreferences.getUser();
  //
  //   try {
  //
  //     final response = await _postRequest('${Common.dashboard}?userIds=${_user?.id}');
  //
  //     if(response.body.isNotEmpty){
  //
  //       OrderList orderList = OrderList.fromJson(jsonDecode(response.body));
  //
  //       for (var order in jsonDecode(response.body)) {
  //
  //         if (order['ItemList'] != null) {
  //
  //           itemList.addAll((order['ItemList'] as List).map<ItemList>(
  //                   (m) => ItemList.fromJson(Map<String, dynamic>.from(m))
  //           ));
  //
  //           print("error ${itemList.length}");
  //         }
  //
  //       }
  //
  //       // for(int i=0;i<itemList.length;i++){
  //       //
  //       //    _cancel = itemList![i].active == "-1"? ++_cancel:_cancel;
  //       //    _pending = itemList[i].active == "1"? ++_pending:_pending;
  //       //    _delivered = itemList[i].active == "2"? ++_delivered:_delivered;
  //       //
  //       // }
  //
  //       print("error $_delivered");
  //       result = {'status': true, 'message': 'Success', 'order': orderList,'item':itemList};
  //       _setLoading(false);
  //       notifyListeners();
  //
  //     }else{
  //
  //       result = {'status': false, 'message': 'Error','order': '','item': ''};
  //       _setLoading(false);
  //       notifyListeners();
  //
  //     }
  //
  //   } catch (e) {
  //
  //     print("error $e");
  //   }
  //   // print("success "+result);
  //   return result;
  // }

  Future<Map<String, dynamic>> getdeliverydata(BuildContext context) async {

    _setLoading(true);

    var result;
    final userPreferences = Provider.of<Userpreferences>(context, listen: false);
    _user = await userPreferences.getUser();

    try {

      final response = await _postRequest('${Common.dashboard}?userIds=${_user?.id}');

      if (response.body.isNotEmpty) {

        List<dynamic> orderListJson = jsonDecode(response.body);

        orders.clear();
        itemList.clear();
        for (var orderJson in orderListJson) {

          var order = OrderList.fromJson(orderJson);
          orders.add(order);

          int activeStatus = orderJson['active'];
          print("activestatus $activeStatus");

          // if (activeStatus == -1) {
          //   _cancel++;
          // }
          // if (activeStatus == 1) {
          //   _pending++;
          // }
          // if (activeStatus == 2) {
          //   _delivered++;
          // }
          // notifyListeners();

          print("delivered _$_delivered");

          if (orderJson['ItemList'] != null) {
            itemList.addAll((orderJson['ItemList'] as List).map<ItemList>(
                    (m) => ItemList.fromJson(Map<String, dynamic>.from(m))
            ));
          }
          print("error ${itemList.length}");
        }

        result = {
          'status': true,
          'message': 'Success',
          'order': orders, // Here you can return the list of orders
          'item': itemList
        };

        _setLoading(false);
        notifyListeners();

      } else {

        result = {
          'status': false,
          'message': 'Error',
          'order': '',
          'item': ''
        };
        _setLoading(false);
        notifyListeners();
      }

    } catch (e) {
      print("error $e");
      _setLoading(false);
    }

    return result;
  }

  Future<http.Response> _postRequest(String url) async {
    final headers = {'Content-Type': 'application/json'};
    return await http.post(Uri.parse(url), headers: headers);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

}
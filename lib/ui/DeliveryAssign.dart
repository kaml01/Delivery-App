import 'dart:convert';
import 'package:crm_flutter/ui/Dashboard.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:crm_flutter/Model/OrderList.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../Api/Common.dart';
import 'package:dynamic_tabbar/dynamic_tabbar.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../Helper/AuthProvider.dart';
import '../Helper/UserPreferences.dart';

class DeliveryAssign extends StatefulWidget {

  const DeliveryAssign({super.key});

  @override
  State<DeliveryAssign> createState() => _DeliveryAssignState();

}

class _DeliveryAssignState extends State<DeliveryAssign> {

  Future<List<OrderList>>? assigndata;
  List<OrderList> datalist = [];
  List<String> zonelist = [];
  bool isScrollable = false;
  bool showNextIcon = true;
  bool showBackIcon = true;
  List<TabData> tabs = [];
  Future<List<TabData>>? futuredetails;
  List<bool> cb_value = [];
  List<int> item_id_list = [];
  int item = 0;
  String userid = "";

  @override
  void initState() {
    super.initState();
    cb_value.add(false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AuthProvider auth = Provider.of<AuthProvider>(context, listen: false);
      getuserdata(context, auth);
    });
    futuredetails = getdeliverydata();
  }

  getuserdata(BuildContext context,AuthProvider auth) async {

    Provider.of<Userpreferences>(context, listen: false).getUser().then((
        onValue) {
       userid = onValue.id.toString();
    });

  }

  Future<List<TabData>> getdeliverydata() async {

    try {
      Map<String, String> headers = {
        'Content-Type': 'application/json',
      };

      var response = await http.post(
          Uri.parse('${Common.IP_URL}GetAllOrderDetail'),
          headers: headers);

      final list = jsonDecode(response.body);

      datalist = list
          .map<OrderList>(
              (m) => OrderList.fromJson(Map<String, dynamic>.from(m)))
          .toList();

      List<String> templist = [];

      try {
        for (int i = 0; i < datalist.length; i++) {
          templist.add(datalist[i].zoneName.toString());
        }

        zonelist = templist.toSet().toList();
        setState(() {
          cb_value = List<bool>.filled(datalist.length, false);
        });

        for (int i = 0; i < zonelist.length; i++) {
          tabs.add(TabData(
              index: i,
              title: Tab(
                child: Text(zonelist[i]),
              ),
              content: lisdata(i)));
        }
      } catch (e) {}
    } catch (e) {}

    return tabs;
  }

  Widget lisdata(i) => Container(
      width: double.infinity,
      child: StatefulBuilder(builder: (context, setState) {
        int j = 0;
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: datalist.length,
          itemBuilder: (BuildContext buildContext, int index) {
            return datalist[index].zoneName == zonelist[i]
                ? ListTile(
              title: Container(
                  decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius:
                      BorderRadius.all(Radius.circular(10.0))),
                  padding: EdgeInsets.all(10),
                  // height: 130,
                  child: Column(
                    children: [

                      Row(
                        children: [
                          Text(
                            datalist[index].orderId.toString(),
                            style: TextStyle(
                                fontWeight: FontWeight.w300,
                                fontFamily: 'OpenSans'),
                          ),
                          Expanded(
                            child: CheckboxListTile(
                                value: cb_value[index],
                                onChanged: (newValue) {
                                  setState(() {
                                    cb_value[index] = newValue!;

                                    if (newValue) {
                                      item_id_list.add(
                                          datalist[index]
                                              .orderId!
                                              .toInt());
                                    } else {
                                      item_id_list.remove(
                                          datalist[index]
                                              .orderId!
                                              .toInt());
                                    }
                                  });

                                  //  if(newValue == true){
                                  //
                                  //    setState((){
                                  //
                                  //      item_id_list.add(datalist[index].orderId!.toInt());
                                  //      cb_value[index] = newValue!;
                                  //
                                  //    });
                                  //
                                  //  }else{
                                  //
                                  //    item =0;
                                  //    setState((){
                                  //
                                  //      item_id_list.remove(datalist[index].orderId!.toInt());
                                  //      cb_value[index] = newValue!;
                                  //
                                  //   });
                                  //
                                  // }
                                }),
                          )
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          datalist[index].custName.toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.w300,
                              fontFamily: 'OpenSans'),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          datalist[index].custMobile.toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.w300,
                              fontFamily: 'OpenSans'),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          datalist[index]
                              .address
                              .toString()
                              .replaceAll("\n", ""),
                          style: TextStyle(
                              fontWeight: FontWeight.w300,
                              fontFamily: 'OpenSans'),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          datalist[index].itemName.toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontFamily: 'OpenSans'),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          datalist[index].insertedDate.toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontFamily: 'OpenSans'),
                        ),
                      ),
                      Row(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              datalist[index].itemQty.toString()+" Qty",
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'OpenSans'),
                            ),
                          ),
                          SizedBox(width: 50,),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Rs. "+
                                datalist[index].itemTotalAmount.toString(),
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'OpenSans'),
                            ),
                          ),

                        ],
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Caller : "+
                          datalist[index].callerName.toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontFamily: 'OpenSans'),
                        ),
                      ),

                    ],
                  )),
            ):Container();
           },
          );
    }));

  Future<List<TabData>> assignshops() async {

    try {

      Map<String, String> headers = {
        'Content-Type': 'application/json',
      };


        var response = await http.post(
            Uri.parse(
                '${Common.IP_URL}AssignOrder?userId=$userid&orderidJSON=${item_id_list.toString()}'),
            headers: headers);
      print(response.body.toString());
        String message = json.decode(response.body)["Message"];


        Fluttertoast.showToast(
            msg: "$message",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            timeInSecForIosWeb: 1,
            backgroundColor: Colors.black,
            textColor: Colors.white,
            fontSize: 16.0);

        Navigator.push(
            context, MaterialPageRoute(builder: (context) => Dashboard()));

    } catch (e) {
        Fluttertoast.showToast(msg: "$e");
    }

    return tabs;
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assign Order'),
        leading: GestureDetector(
          onTap: () {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (context) => Dashboard()));
          },
          child: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        actions: [
          Padding(
              padding: EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () {
                  assign(context);
                },
                child: Text("Count : ${datalist.length}"),
          )),
          Padding(
              padding: EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () {
                  assign(context);
                },
                child: Image.asset('assets/Images/tick.png',
                    width: 30, height: 30),
              ))
        ],
      ),
      body: Column(
        children: <Widget>[
          FutureBuilder<List>(
              future: futuredetails,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Expanded(
                      child: Container(
                          width: double.infinity,
                          // height: 800,
                          child: tabs.isNotEmpty
                              ? DynamicTabBarWidget(
                                  dynamicTabs: tabs,
                                  isScrollable: true,
                                  onAddTabMoveTo: MoveToTab.last,
                                  onTabControllerUpdated: (TabController) {},
                             )
                          : Text('No Data')));
                   }
                return Container();
              })
        ],
      ),
    );
  }

  void assign(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (BuildContext context) => AlertDialog(
        content: const Text('Are you sure?'),
        actions: <TextButton>[
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              if (item_id_list.length > 0) {
                Navigator.pop(context);
                assignshops();
              } else {
                Navigator.pop(context);
                Fluttertoast.showToast(msg: "Please select orders");
              }
            },
            child: const Text('Yes'),
          )
        ],
      ),
    );
  }

}

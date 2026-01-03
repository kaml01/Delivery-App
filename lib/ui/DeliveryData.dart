import 'package:crm_flutter/Model/ItemList.dart';
import 'package:crm_flutter/ui/SearchScreen.dart';
import 'package:flutter_multi_select_items/flutter_multi_select_items.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity/connectivity.dart';
import 'package:crm_flutter/Helper/DatabaseHelper.dart';
import 'package:crm_flutter/Model/PaymentJSON.dart';
import 'package:crm_flutter/Helper/PaymentDatabaseHelper.dart';
import 'package:crm_flutter/Model/Items.dart';
import 'package:crm_flutter/Model/OrderList.dart';
import 'package:crm_flutter/Model/Payment.dart';
import 'package:crm_flutter/Model/Paymentdetails.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../Api/Common.dart';
import '../Helper/AuthProvider.dart';
import '../Helper/UserPreferences.dart';
import 'Dashboard.dart';
import 'LoginScreen.dart';

class NumberList {

  String number;
  int index;
  NumberList({required this.number, required this.index});

}

class DeliveryData extends StatefulWidget {

  @override
  State<StatefulWidget> createState() {
    return DeliveryDataState();
  }

}

class DeliveryDataState extends State<DeliveryData> {

  List<OrderList> order_list = [];
  List<ItemList> item_list = [];
  List<String> payment_details = [];
  List<OrderList> orderList = [];
  String empid = "", name = "", mobile = "",payment ="COD",radioItemHolder = '';
  double amount = 0.0;
  List<String> paymentoption = ["COD","PAYTM","GPAY","PHONEPE"];
  Map<String, bool> values = {
    'COD': false,
    'PAYTM': false,
  };
  List<NumberList> nList = [

    NumberList(
      index: 1,
      number: "COD",
    ),

    NumberList(
      index: 2,
      number: "Paytm",
    ),

    NumberList(
      index: 3,
      number: "Net Banking",
    ),

  ];
  MultiSelectController controller = new MultiSelectController();
  TextEditingController reference_id = new TextEditingController();
  TextEditingController bal_amtc = new TextEditingController();
  TextEditingController t_amt = new TextEditingController();
  TextEditingController cancelreason = new TextEditingController();
  List _selecteCategorysID = [];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool valuesecond = false,valuefirst = false,select_all = false;
  List<Items> json_data = [];
  List<int> amnt_total = [], json_payment = [], selec_itemid = [],
      item_id_list = [];
  List<PaymentJSON> list_data = [];
  List<Paymentdetails> payment_data = [];
  List<Payment> delivery_data = [];
  String _connectionStatus = 'Unknown';
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;
  late ExpandableController categoryController;
  final paymenthepler = PaymentDatabaseHelper.instance;
  List<OrderList>? filteredShops;
  final _formKey = GlobalKey<FormState>();
  bool bal_amt = false, ref_amt = false,payement_status = false;
  List multiSelectList = [];
  int id = 1,selected = 0,item=0,userid=0,count = 0,item_val = 0, item_id =0;
  TextEditingController _searchController = TextEditingController();
  Future<List<OrderList>>? furturedist;
  List<bool> cb_value = [];
  bool? check1 = false;

  @override
  void initState() {
    super.initState();

    cb_value.add(false);
    categoryController = ExpandableController(initialExpanded: false);

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    initConnectivity();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getuserdata(context);
    });

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Provider.of<AuthProvider>(context, listen: false).getdeliverydata(context);
    // });
  }

  /*init*/
  Future<void> initConnectivity() async {

    ConnectivityResult result = ConnectivityResult.none;

    try {
      result = await _connectivity.checkConnectivity();
    } on PlatformException catch (e) {
      print(e.toString());
    }

    if (!mounted) {
      return Future.value(null);
    }

    return _updateConnectionStatus(result);
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {

    switch (result) {

      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.none:
        setState(() => _connectionStatus = 'Failed to get connectivity');
        break;
      default:
        setState(() => _connectionStatus = 'Failed to get connectivity.');
        break;

    }

  }

  /* to receive empid*/
  getuserdata(BuildContext context) async {

    Provider.of<Userpreferences>(context, listen: false).getUser().then((
        onValue) {
      empid = onValue.id.toString();
      print("empid $empid");
      furturedist = getdeliverydata(empid,context);
    });

  }

  /*check interet for delivery data*/
  checkinternetconnection(String status,BuildContext context) async {

    try {

      final result = await InternetAddress.lookup('www.google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {

        if (status == 'Cancel') {

          // updatestatus(status);

        } else {

          // updatepaymentdata(status);

        }

      }

    } on SocketException catch (_) {

      int result = 0;
      int bal = 0;

      if (bal_amtc.text == "") {
        bal = 0;
        result = amount.toInt();
      } else {
        bal = int.tryParse(bal_amtc.text)!;
        if (amount.toInt() > bal) {
          result = amount.toInt() - int.tryParse(bal_amtc.text)!;
        }
      }

      json_data.forEach((element) {
        payment_details.forEach((paymentelement) {
          if (paymentelement.trim() == "PAYTM") {
            print("Paytm${element.item_id}$paymentelement${amount.toInt()}${reference_id.text}");

            insertpayment(element.item_id, paymentelement, bal_amtc.text, reference_id.text,
                int.parse(empid), status);
          } else if (paymentelement == "COD") {
            // print("CODD${element.item_id}$paymentelement$result");
            insertpayment(element.item_id, paymentelement, result,
                reference_id.text,empid, status);
          }
          else {

            insertpayment(element.item_id, paymentelement, bal,
                empid, reference_id.text, status);
          }

        });
      });

    }
  }

  @override
  Widget build(BuildContext context) {

    return WillPopScope(
        onWillPop: () {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) =>Dashboard()));
          //_onBackPressed();
          return new Future(() => true);
        },
        child:Scaffold(
            key: _scaffoldKey,
            appBar: AppBar(
              backgroundColor: Color(0xff18325e),
              title: Text("Delivery Details",style: TextStyle(color:Colors.white),),
              leading: GestureDetector(
                onTap: (){
                  Navigator.pushReplacement(
                      context, MaterialPageRoute(builder: (context) =>Dashboard()));
                  // _onBackPressed();

                },
                child: const Icon(Icons.arrow_back,color:Colors.white),
              ),
              actions: [

                IconButton(
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => SearchScreen(orderList:orderList))),
                    icon: Icon(
                      Icons.search_rounded,
                      color: Colors.white,
                    )),

              ],
            ),
            body: Container(
                color: Colors.white,
                child:  FutureBuilder<List<OrderList>>(
                    future: furturedist,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Container(
                            width:double.infinity,
                            height: double.infinity,
                            padding:EdgeInsets.all(7),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                border: Border.all(color: Color(0xFFD2C7C7))
                            ),
                            margin:EdgeInsets.all(10),
                            child: ListView.builder(

                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: snapshot.data?.length,
                                itemBuilder: (context, index) {
                                  return _buildList(snapshot.data![index],index);
                                }

                            )
                        );
                      }
                      return Container();
                    })
            )

        )

    );

  }

  nointernet() {

    Fluttertoast.showToast(
        msg: "No internet connection",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0);

  }

  Widget _buildList(OrderList list,index) {

    int active =0;

    for(int i=0;i<list.itemList!.length;i++){
      active = int.parse(list.itemList![i].active.toString())>1?++active:active;
    }

    item = 0;
    return StatefulBuilder(
        builder: (context,setState) {
          return GestureDetector(
            onTap: active == 0 ?(){

              userid = list.id!;
              showitemlist(context,list.itemList,list.orderId,item,list.custName,list.custMobile);

            }:null,
            child: Container(
              padding: EdgeInsets.all(15),
              decoration:BoxDecoration(
                color: active >0 ? Colors.grey[100]:Colors.white,
                border: Border.all(color: Colors.white,width: 1, style: BorderStyle.solid,),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [

                  Align(
                    alignment: Alignment.centerLeft,
                    child:Text(list.custName.toString(),style: TextStyle(fontSize:16,fontFamily: 'OpenSans',color: active >0 ? Colors.grey[500]:Colors.black),),
                  ),

                  Align(
                      alignment: Alignment.centerLeft,
                      child:Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Text(list.custMobile.toString(),style: TextStyle(fontWeight: FontWeight.w300,fontFamily: 'OpenSans',color: active >0 ? Colors.grey[500]:Colors.black),),

                      )),

                  Align(
                      alignment: Alignment.centerLeft,
                      child:Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Text(list.address.toString(),style: TextStyle(fontWeight: FontWeight.w300,fontFamily: 'OpenSans',color: active >0 ? Colors.grey[500]:Colors.black),),

                      )),

                  Align(
                    alignment: Alignment.centerLeft,
                    child:Padding(
                      padding: EdgeInsets.only(top: 5),
                      child:Text(list.insertedDate.toString(),style: TextStyle(fontWeight: FontWeight.w300,fontFamily: 'OpenSans',color: active >0 ? Colors.grey[500]:Colors.black),),
                    ),),

                ],
              ),
            ),
          );
        }
    );

  }

  Future<void> showitemlist(BuildContext contextt,list,orderId,item,customername,customermobile) async {

    setState((){
      cb_value = List<bool>.filled(list.length, false);
    });

    return showDialog<void>(
      context: contextt,
      builder: (BuildContext context) {
        contextt = context;
        return StatefulBuilder(
            builder: (context,setState){
              return Container(
                child:  AlertDialog(
                    title: Center(
                      child: Text('Item Details'),
                    ),
                    content:SizedBox(
                      width: MediaQuery.of(context).size.width * 0.5,
                      child: SingleChildScrollView(
                        child:  Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            Row(
                              children: [

                                Expanded(flex: 3,
                                  child:  Text("Item",style: TextStyle(fontSize: 16, color: Colors.black,fontWeight: FontWeight.bold)),),
                                Expanded(flex: 1,
                                  child:  Text("Qty",style: TextStyle(fontSize: 16, color: Colors.black,fontWeight: FontWeight.bold)),),
                                Expanded(flex: 1,
                                    child:  Text("Total",style: TextStyle(fontSize: 16, color: Colors.black,fontWeight: FontWeight.bold)))

                              ],
                            ),

                            Flexible(
                              child:ListView.builder(
                                shrinkWrap: true,
                                itemCount: list.length,
                                itemBuilder: (context, index) =>
                                    Container(

                                      margin: EdgeInsets.only(top: 10),
                                      child: Column(
                                        children: [

                                          Row(
                                            children: [

                                              Expanded(
                                                  flex: 3,
                                                  child: Text(list[index].itemName,style: TextStyle(fontWeight: FontWeight.w300,fontFamily: 'OpenSans',color: Colors.black),)),

                                              Expanded(
                                                flex: 1,
                                                child: Text(list[index].itemQty.toString(),style: TextStyle(fontWeight: FontWeight.w300,fontFamily: 'OpenSans',color: Colors.black),),),

                                              Expanded(
                                                flex: 1,
                                                child: Text(list[index].itemTotalAmount.toString(),style: TextStyle(fontWeight: FontWeight.w300,fontFamily: 'OpenSans',color: Colors.black),),),

                                              Expanded(
                                                  flex: 1,
                                                  child: CheckboxListTile(
                                                      value: cb_value[index],
                                                      onChanged: (newValue) {

                                                        if(newValue == true){

                                                          item += list[index].itemTotalAmount!;
                                                          print("item list ${list[index].odrItemId}");

                                                          setState((){
                                                            item_id_list.add(list[index].odrItemId);
                                                          });

                                                        }else{

                                                          item =0;
                                                          // print("length1 ${item_id_list.length} $index");

                                                          setState((){
                                                            item_id_list.remove(list[index].odrItemId);
                                                          });

                                                          //print("length2 ${item_id_list.length}");

                                                        }

                                                        setState((){
                                                          cb_value[index] = newValue!;

                                                        });

                                                        // print("item total $item");

                                                      }

                                                  )
                                              )

                                            ],
                                          ),

                                        ],
                                      ),

                                    ),
                              ),
                            ),

                            GestureDetector(

                                onTap: () {

                                  print("item length ${item_id_list.length}");

                                  if(item_id_list.length!=0){

                                    showpaymentdetails(contextt,item,orderId,customername,customermobile);

                                  }else{

                                    Fluttertoast.showToast(msg: "Select item");
                                  }

                                },
                                child: Center(
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    margin: EdgeInsets.only(left: 10,
                                        top: 35,
                                        right: 10),
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Color(0xff18325e),
                                      borderRadius:
                                      BorderRadius.all(Radius.circular(10.0)),
                                    ),
                                    child: Center(
                                        child: Text(
                                          "PAYMENT DETAILS",
                                          style: TextStyle(color: Colors.white,fontSize: 12),
                                        )
                                    ),

                                  ),
                                )

                            ),

                            Row(
                              children: [

                                Expanded(
                                  flex: 1,
                                  child:  GestureDetector(
                                    onTap: () {

                                      if(payement_status==true){

                                        updatestatus("Delivered",orderId,"",customername,customermobile);

                                      }else{

                                        Fluttertoast.showToast(msg: "Please update payment details");

                                      }

                                    },
                                    child:Container(
                                      margin: EdgeInsets.only(left: 10,
                                          top: 35,
                                          right: 10),
                                      width:90,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: Color(0xff18325e),
                                        borderRadius:
                                        BorderRadius.all(Radius.circular(10.0)),
                                      ),
                                      child: Center(
                                          child: Text(
                                            "DELIVERED",
                                            style: TextStyle(color: Colors.white,fontSize: 12),
                                          )
                                      ),
                                    ),
                                  ),),

                                Expanded(
                                    flex: 1,
                                    child:GestureDetector(

                                      onTap: () {

                                        if(item_id_list.length !=0) {
                                          //updatestatus("Cancel", orderId);
                                          cancelreasondialog(context,orderId);

                                        }else{
                                          Fluttertoast.showToast(msg: "Please select item ");
                                        }

                                        for(int i=0;i<selec_itemid.length;i++){
                                          print("${selec_itemid[i]}");
                                        }

                                      },

                                      child: Container(
                                        margin: EdgeInsets.only(left: 10,
                                            top: 35,
                                            right: 10),
                                        width:90,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: Color(0xff18325e),
                                          borderRadius:
                                          BorderRadius.all(Radius.circular(10.0)),
                                        ),

                                        child: Center(
                                            child: Text(
                                              "CANCEL",
                                              style: TextStyle(color: Colors.white,fontSize: 12),
                                            )
                                        ),

                                      ),

                                    )
                                )

                              ],
                            ),

                          ],

                        ),
                      ),
                    )
                ),
              );
              }
          );
      },
    );

  }

  void cancelreasondialog(BuildContext context,orderId) async{

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {

        return StatefulBuilder(
            builder: (context,setState){
              return AlertDialog(
                title: Center(
                  child: Text('Cancel Reason'),
                ),
                content: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    height: 50,
                    child: Column(
                      children: [

                        TextFormField(

                          controller: cancelreason,
                          decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Reason'),
                        ),

                      ],
                    )
                ),

                actions: <Widget>[

                  TextButton(
                    child: Text('Cancel'),
                    onPressed: () {
                      Navigator.of(context).pop(); // Close the dialog
                    },
                  ),

                  TextButton(
                    child: Text('Submit'),
                    onPressed: () {
                      updatestatus("Cancel", orderId,cancelreason.text,"","");
                    },
                  ),

                ],

              );
            });

      },
    );

  }

  void showpaymentdetails(BuildContext contextt,item,orderid,customername,customermobile) async {

    t_amt.text = item.toString();
    reference_id.text = "";
    return showDialog<void>(
      context: contextt,
      barrierDismissible: false,
      builder: (BuildContext context) {
        contextt = context;

        return StatefulBuilder(
            builder: (context,setState){
              return AlertDialog(
                title: Center(
                  child: Text('Payment Details'),
                ),
                content: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    height: 150,
                    child: Column(
                      children: [

                        TextFormField(
                          keyboardType: TextInputType.none,
                          controller: t_amt,
                          decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Total Amount'),
                        ),

                        DropdownButton<String>(
                          value: payment,
                          isExpanded: true,
                          elevation: 80,
                          hint: Text("Select payment option",style: TextStyle(fontSize:16,fontFamily: 'OpenSans',fontWeight: FontWeight.w100),),
                          style: TextStyle(color: Color(0xFF063A06)),
                          underline: Container(),
                          onChanged: (String? value) {
                            setState(() {
                              payment = value.toString();
                            });
                          },

                          items: paymentoption.map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                        ) ,

                        TextFormField(
                          keyboardType: TextInputType.number,
                          controller: reference_id,
                          decoration: InputDecoration(
                              border: InputBorder.none,
                              hintStyle: TextStyle(fontFamily: 'OpenSans',fontSize: 16.0, color: Colors.grey),
                              hintText: 'Reference Number'),
                        )

                      ],
                    )
                ),

                actions: <Widget>[

                  TextButton(
                    child: Text('Submit'),
                    onPressed: () {

                      // if(payment!="COD" && reference_id.text == ""){
                      //
                      //   Fluttertoast.showToast(msg: "Please enter reference number");
                      //
                      // }else {

                      updatepaymentdata("",orderid,customername,customermobile);
                      Navigator.of(context).pop();

                      //  }

                    },
                  ),

                  TextButton(
                    child: Text('Cancel'),
                    onPressed: () {
                      Navigator.of(context).pop(); // Close the dialog
                    },
                  ),

                ],

              );
            });
      },
    );
  }

  /*get delivery details online*/
  Future<List<OrderList>> getdeliverydata(String empid,context) async {

    try{

      Map<String, String> headers = {
        'Content-Type': 'application/json',
      };

      var response = await http.post(
          Uri.parse('${Common.IP_URL}Customerdetails?userIds=$empid'),
          headers: headers);

      final list = jsonDecode(response.body);

      orderList = list.map<OrderList>((m) => OrderList.fromJson(Map<String, dynamic>.from(m))).toList();

      item_list = list.map<ItemList>((m) => ItemList.fromJson(Map<String, dynamic>.from(m))).toList();

      try{

        for(int i=0;i<orderList.length;i++){

          for(int j=0;j<orderList[i].itemList!.length;j++) {
            print("itemlist ${orderList[i].itemList![j].odrItemId}");
          }

        }

      }catch(e){
        print("itemlist $e");
      }

    }catch(e){
      print("itemlistt $e");
    }

    //  for (int i = 0; i < orderList.length; i++) {
    //    for (int j = 0;j < orderList[i].itemList!.length;j++) {
    //     if (orderList[i].itemList![j].active == "Pending"){
    //        var contain = order_list.where((element) => element.custName == orderList.custName);
    // //       if(contain.isEmpty){
    //          if(mounted){
    //
    //            setState(() {
    //
    //              order_list.add(OrderList(id: orderList.id,
    //                   custMobile: orderList.custMobile,
    //                   custName: orderList.custName,
    //                   zoneId: orderList.zoneId,
    //                  zoneName: orderList.zoneName,
    //                  areaId: orderList.areaId,
    //                  areaName: orderList.areaName,
    //                   stateId: orderList.stateId,
    //                  stateName: orderList.stateName,
    //                   landmark: orderList.landmark,
    //                   address: orderList.address,
    //                   pincode: orderList.pincode,
    //                   totalPrice: orderList.totalPrice,
    //                   totalQty: orderList.totalQty,
    //                   paymentMode: orderList.paymentMode,
    //                   paymentRemark: orderList.paymentRemark,
    //                   paymentNumber: orderList.paymentNumber,
    //                   remark: orderList.remark,
    //                   callerId: orderList.callerId,
    //                   deliveryAssignId: orderList.deliveryAssignId,
    //                   deliveryAssignName: orderList.deliveryAssignName,
    //                   deliveryAssignDate: orderList.deliveryAssignDate,
    //                   callerName: orderList.callerName,
    //                   source: orderList.source,
    //                   insertedDate: orderList.insertedDate,
    //                   itemCoupon: orderList.itemCoupon,
    //                   itemList: orderList.itemList![i]));
    //             });
    //
    //           }
    //
    //         }else{
    //
    //          }
    //        }
    //
    //     }
    //   }

    // if (order_list.length == 0) {
    //
    //   Fluttertoast.showToast(
    //       msg: "Sorry No Data",
    //       toastLength: Toast.LENGTH_SHORT,
    //       gravity: ToastGravity.BOTTOM,
    //       timeInSecForIosWeb: 1,
    //       backgroundColor: Colors.black,
    //       textColor: Colors.white,
    //       fontSize: 16.0);
    //   // Navigator.pushReplacement(
    //   //     context, MaterialPageRoute(builder: (context) =>Dashboard()));
    //
    // }

    // for (int i = 0; i < order_list.length; i++) {
    //
    //  // for (int j = 0; j < order_list[i].itemList[i].; j++) {
    //     // if ( order_list[i].itemDetails[j].active == "Pending") {
    //    // print("$i $j");
    //     print( order_list[i].custName! +"" +order_list[i].itemList!.itemName +"" +order_list[i].itemList!.active);
    //   //  }
    //   // }
    // }
    return orderList;
  }

  /*insert update online*/
  Future updatestatus(String status,int orderid,reason ,String customername,String customermobile) async {

    var response = await http.post(
      Uri.parse('${Common.IP_URL}UpdateDeliveryStatus2?newStatus=$status&itemidJSON=${item_id_list.toString()}&OID=$orderid&username=$name&Remark=$reason'),
      headers: {'Content-Type': 'application/json',},
    );

    Map<String, dynamic> response_data = json.decode(response.body);
    print("Error Message ${response_data['Message']}");

    if (response_data['Message'] == "Delivery status updated successfully.") {

      if(status == "Delivered"){
        sendmessage(customername,customermobile);
      }

      Fluttertoast.showToast(msg: "Delivery Record updated successfully",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (BuildContext context) => super.widget));
      });

    } else {

      Fluttertoast.showToast(
          msg: "Delivery ${response_data['message']}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0);

    }

    setState(() {
      select_all = false;
    });

    json_data.clear();

  }

  Future sendmessage(String customername,String customermobile) async {

    var response = await http.post(
      Uri.parse('http://bhashsms.com/api/sendmsg.php?user=jivowellness&pass=jivo@123&sender=JIVOJI&phone=9958737757&text=Dear Customer, Your order is delivered.Team Jivo.&priority=ndnd&stype=normal'),
      headers: {'Content-Type': 'application/json',},
    );

    // var response = await http.post(
    // Uri.parse('http://bhashsms.com/api/sendmsg.php?user=jivowellness&pass=jivo@123&sender=JIVOJI&phone=9958737757&text=Your order has been delivered.Team Jivo.&priority=ndnd&stype=normal'),
    // headers: {'Content-Type': 'application/json',},
    // );

    //Fluttertoast.showToast(msg: customername+""+customermobile);

  }

  /*insert payment details*/
  void updatepaymentdata(String status,int orderid, String customername,String customermobile) async {

    print("${reference_id.text} ${t_amt.text} $payment $orderid");

    var response = await http.post(Uri.parse('${Common.IP_URL}Payment?reference_id=${reference_id.text}&t_amt=${t_amt.text}&payment_option=$payment&orderId=$orderid'),
      headers: {'Content-Type': 'application/json',},
    );

    Map<String, dynamic> response_data = json.decode(response.body);

    if(response_data['Message'] == "Order Assigned successfully.") {
      payement_status  = true;
      Fluttertoast.showToast(
          msg: "Record Saved Successfully..",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0);

      // updatestatus(status);

      json_data.clear();

    } else {
      payement_status  = false;
      Fluttertoast.showToast(
          msg: "${response_data['message']}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0);

    }

  }

  /* insert delivery details offline*/
  void _insert(item_id, action) async {

    Map<String, dynamic> row = {
      DatabaseHelper.columnItem: item_id,
      DatabaseHelper.columnAction: action
    };

    Payment payment = Payment.fromMap(row);
    final id = await paymenthepler.insert(payment);

    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (BuildContext context) => super.widget));

  }

  /* insert payment details offline*/
  void insertpayment(itemid, mode, amount, reference_id, delivery_boy, status) async {

    Map<String, dynamic> row = {
      PaymentDatabaseHelper.itemId: itemid.toString(),
      PaymentDatabaseHelper.PayMode: mode,
      PaymentDatabaseHelper.PayAmount: amount.toString(),
      PaymentDatabaseHelper.ReferenceNumber: reference_id,
      PaymentDatabaseHelper.deliveryBoyID: delivery_boy,
    };

    Paymentdetails payment = Paymentdetails.fromMap(row);
    final id = await paymenthepler.insert_payment(payment);

    _insert(itemid, status);

  }

}


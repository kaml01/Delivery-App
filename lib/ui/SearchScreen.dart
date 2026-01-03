import 'dart:convert';
import 'package:crm_flutter/Model/OrderList.dart';
import 'package:crm_flutter/ui/DeliveryData.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../Api/Common.dart';
import '../Model/ItemList.dart';

class SearchScreen extends StatefulWidget {
  List<OrderList> orderList = [];

  SearchScreen({required this.orderList});

  @override
  State<StatefulWidget> createState() {
    return SearchShopsState();
  }

}

class SearchShopsState extends State<SearchScreen> {

  String payment ="COD";
  TextEditingController t_amt = new TextEditingController();
  TextEditingController reference_id = new TextEditingController();
  List<OrderList> json_data = [];
  bool select_all = false;
  int count = 0,item=0;
  List<OrderList> filteredShops=[];
  List<OrderList> orderList = [];
  List<ItemList> item_list = [];
  String empid = "", name = "", mobile = "";
  bool _isLoading = false;
  Future<List<OrderList>>? furturedist;
  TextEditingController _searchController = TextEditingController();
  int userid=0;
  List<bool> cb_value = [];
  List<int> item_id_list = [];
  bool payement_status = false;
  List<int> selec_itemid = [],json_payment = [];
  List<String> paymentoption = ["COD","PAYTM","GPAY","PHONEPE"];

  @override
  void initState() {
    super.initState();
    getuserdata(context);
  }

  getuserdata(BuildContext context) async   {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      empid = prefs.getInt('empid').toString();
      name = prefs.getString('Name').toString();
    });

    furturedist = getdeliverydata(empid,context);

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => DeliveryData()),
            );
          },
          child: Icon(Icons.arrow_back, color: Color(0xFF063A06)),
        ),
        title: TextField(
          controller: _searchController,
          onChanged: (value) {
            filterShops(value);
          },
          decoration: InputDecoration(
            hintText: 'Search',
            border: InputBorder.none,
          ),
          style: TextStyle(color: Colors.black),
        ),
        // actions: [
        //   IconButton(
        //     icon: Icon(Icons.search),
        //     onPressed: () {
        //
        //     },
        //   ),
        // ],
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
                          itemCount: filteredShops.length,
                          itemBuilder: (context, index) {
                            return _buildList(snapshot.data![index],index);
                          }

                      )
                  );
                }
                return Container();
              })
      )
    );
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
              showitemlist(context,list.itemList,list.orderId,item);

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
                    child:Text(filteredShops[index].custName.toString(),style: TextStyle(fontSize:16,fontFamily: 'OpenSans',color: active >0 ? Colors.grey[500]:Colors.black),),
                  ),

                  Align(
                      alignment: Alignment.centerLeft,
                      child:Padding(
                        padding: EdgeInsets.only(top: 5),
                        child: Text(filteredShops[index].custMobile.toString(),style: TextStyle(fontWeight: FontWeight.w300,fontFamily: 'OpenSans',color: active >0 ? Colors.grey[500]:Colors.black),),

                   )),

                  Align(
                    alignment: Alignment.centerLeft,
                    child:Padding(
                      padding: EdgeInsets.only(top: 5),
                      child:Text(filteredShops[index].insertedDate.toString(),style: TextStyle(fontWeight: FontWeight.w300,fontFamily: 'OpenSans',color: active >0 ? Colors.grey[500]:Colors.black),),
                    ),),

                ],
              ),
            ),
          );
        }
    );

  }

  Future<void> showitemlist(BuildContext contextt,list,orderId,item) async {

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

                                    showpaymentdetails(contextt,item,orderId);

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

                                        updatestatus("Delivered",orderId);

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
                                          updatestatus("Cancel", orderId);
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

                                    ))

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

  /*insert update online*/
  Future updatestatus(String status,int orderid) async {

    print("username password $name");

    var response = await http.post(
      Uri.parse('${Common.IP_URL}UpdateDeliveryStatus2?newStatus=$status&itemidJSON=${item_id_list.toString()}&OID=$orderid&username=$name'),
      headers: {'Content-Type': 'application/json',},
    );

    Map<String, dynamic> response_data = json.decode(response.body);
    print("Error Message ${response_data['Message']}");

    if (response_data['Message'] == "Delivery status updated successfully.") {

      Fluttertoast.showToast(msg: "Delivery Record updated succesfully",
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

  void showpaymentdetails(BuildContext contextt,item,orderid) async {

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
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter reference number';
                            }
                          },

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

                      if(payment!="COD" && reference_id.text == ""){

                        Fluttertoast.showToast(msg: "Please enter reference number");

                      }else {

                        updatepaymentdata("",orderid);
                        Navigator.of(context).pop();

                      }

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

  void filterShops(String searchQuery) {
    print("search");
    if (searchQuery.isNotEmpty) {
      print("search1");
      List<OrderList> filteredList = orderList.where(
            (shop) =>
        shop.custMobile!
            .toLowerCase()
            .contains(searchQuery.toLowerCase()) ||
            shop.custName
                .toString()
                .toLowerCase()
                .contains(searchQuery.toLowerCase()),
      ).toList();

      setState(() {
        filteredShops = filteredList;
        count = filteredList.length;
      });
      print("${filteredShops?.length}");
    } else {
      print("search2");
      setState(() {
        filteredShops = orderList;
        count = orderList.length;
      });

    }
  }

  /*insert payment details*/
  Future updatepaymentdata(String status,int orderid) async {

    // print("${reference_id.text} ${t_amt.text} $payment $orderid");

    var response = await http.post(Uri.parse('${Common.IP_URL}Payment?reference_id=${reference_id.text}&t_amt=${t_amt.text}&payment_option=$payment&orderId=$orderid'),
      headers: {'Content-Type': 'application/json',},
    );

    Map<String, dynamic> response_data = json.decode(response.body);

    if(response_data['Message'] == "Delivery status updated successfully.") {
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

        setState(() {
          count = orderList.length;
          filteredShops = orderList;
        });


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

}


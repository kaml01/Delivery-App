import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Api/Common.dart';
import '../Helper/AuthProvider.dart';
import '../Model/ItemList.dart';
import '../Model/OrderList.dart';
import 'Dashboard.dart';

class Inventorydetails extends StatefulWidget {

  const Inventorydetails({super.key});

  @override
  State<Inventorydetails> createState() => _InventorydetailsState();

}

class _InventorydetailsState extends State<Inventorydetails> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).getdeliverydata(context);
    });

  }

  @override
  Widget build(BuildContext context) {

    return WillPopScope(
      onWillPop: () {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => Dashboard()));
        return Future.value(true);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xff18325e),
          title: Text(
            "Inventory Details",
            style: TextStyle(color: Colors.white),
          ),
          leading: GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (context) => Dashboard()));
            },
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        body: Container(
          color: Colors.white,
          child: Consumer<AuthProvider>(
            builder: (context, provider, child) {
              print("item length ${provider.itemList.length}");
              return Container(
                width: double.infinity,
                height: double.infinity,
                padding: EdgeInsets.all(7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                  border: Border.all(color: Color(0xFFD2C7C7)),
                ),
                margin: EdgeInsets.all(10),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: provider.itemList.length,
                  itemBuilder: (context, index) {
                    final item = provider.itemList[index];
                    return GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.white,
                            width: 1,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 1,
                              child: Text(
                                item.itemName.toString(),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: 'OpenSans',
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Padding(
                                padding: EdgeInsets.only(left: 50),
                                child: Text(
                                  "${item.itemQty.toString()} PCS",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w300,
                                    fontFamily: 'OpenSans',
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );

            },
          ),
        ),
      ),
    );
  }
}

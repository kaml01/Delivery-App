import 'package:crm_flutter/Routes/RoutesName.dart';
import 'package:crm_flutter/ui/DeliveryAssign.dart';
import 'package:crm_flutter/ui/InventoryDetails.dart';
import 'package:crm_flutter/Model/MenuList.dart';
import 'package:crm_flutter/ui/DeliveryData.dart';
import 'package:crm_flutter/ui/LoginScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Helper/UserPreferences.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import '../Model/OrderList.dart';
import '../Model/ItemList.dart';
import '../Helper/AuthProvider.dart';
import 'dart:collection';

class Dashboard extends StatefulWidget {

  @override
  State<StatefulWidget> createState() {
    return DashBoardState();
  }

}

class DashBoardState extends State<Dashboard> {

  String user="";
  List<MenuList> tags = [];
  List<String> menu_name = [];
  List<int> menu_id = [];
  List<String> sub_menu = [];
  List<int> parent_id = [];
  HashMap map1 = new HashMap<int, String>();
  late Future<HashMap<dynamic,dynamic>> futuremenu;
  bool admin_visiblity = false;
  bool delivery_boy_visiblity = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();
  String empid="";
  Future<List<OrderList>>? furturedist;
  List<OrderList> orderList = [];
  List<ItemList> item_list = [];
  int total =0 ,pending =0,delivered=0,cancel =0 ;

  Future<bool> _onBackPressed() async{

    return await showDialog<bool>(
      context: context,
      builder: (context) => new AlertDialog(
        title: new Text('Are you sure?'),
        content: new Text('Do you want to Logout?'),
        actions: <Widget>[

          Row(
            children: [

              Expanded(
                child: new GestureDetector(
                    onTap: () => Navigator.of(context).pop(false),
                    child: Padding(
                      padding: EdgeInsets.all(5),
                      child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xff18325e),
                            borderRadius:
                            BorderRadius.all(Radius.circular(15.0)),
                          ),
                          width: double.infinity,
                          height: 40 ,
                          child: Align(
                              alignment: Alignment.center,
                              child:  Text("No",style: TextStyle(color: Colors.white),)
                          )
                      ),
                    )
                ),
              ),

              Expanded(
                child:  new GestureDetector(
                    onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) =>LoginScreen())),
                    child: Padding(
                      padding: EdgeInsets.all(5),
                      child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xff18325e),
                            borderRadius:
                            BorderRadius.all(Radius.circular(15.0)),
                          ),
                          width: double.infinity,
                          height: 40 ,
                          child: Align(
                              alignment: Alignment.center,
                              child: Text("Yes",style: TextStyle(color: Colors.white),)
                          )
                      ),
                    )
                ),
              )

            ],
          )

        ],
      ),
    ) ?? false;

  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).getdeliverydata(context);
    });
  }

  logout() async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.getString('Name');
    print(prefs.clear());

    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) =>LoginScreen()));

  }

  @override
  Widget build(BuildContext context) {

    return WillPopScope(
      onWillPop: _onBackPressed,
      child:  Scaffold(

        appBar: AppBar(
            title: Text("Dashboard",style: TextStyle(color: Colors.white),),
            backgroundColor:Color(0xff18325e),
            leading: InkWell(
                onTap: () {

                },
                child: IconButton(
                  icon: Icon(Icons.menu,color: Colors.white,),
                  onPressed: () {
                    _scaffoldKey.currentState!.openDrawer();
                  },
                )
            )
        ),
        key: _scaffoldKey,
        body:Consumer<AuthProvider>(
          builder: (context, authProvider, child){
            return Container(
              child: Column(
                children: [

                  Container(
                      width: MediaQuery.of(context).size.width,
                      margin: EdgeInsets.only(top: 10),
                      child: Container(
                          margin: EdgeInsets.only(top: 10),
                          child: Column(
                            children: [

                              Align(
                                  alignment: Alignment.center,
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 10.0),
                                    child: Text(
                                      "Hello ${authProvider.user?.PersonName}",
                                      style: TextStyle(
                                          color: Colors.lightBlue.shade900,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 21),
                                    ),
                                  )
                              ),

                              Padding(
                                padding: EdgeInsets.only(left: 10,top:10,right: 10),
                                child: SizedBox(
                                    width: double.infinity,
                                    height: 150,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Color(0xffdde6f8),
                                        borderRadius: BorderRadius.all(Radius.circular(15.0)),
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [

                                          Row(
                                            children: [

                                              Expanded(
                                                child:Column(
                                                  children: [
                                                    Text("Today's Target",style: TextStyle( color: Colors.blue.shade900,fontWeight: FontWeight.bold)),
                                                    Text("${authProvider.itemList.length}"),
                                                  ],
                                                ),
                                              ),

                                              Expanded(
                                                child:  Column(
                                                  children: [

                                                    Text("Achieved ",style: TextStyle( color: Colors.lightBlue.shade900,fontWeight: FontWeight.bold)),
                                                    Text("${authProvider.delivered}"),

                                                  ],
                                                ),
                                              )

                                            ],
                                          ),

                                          SizedBox(height: 10),

                                          Row(

                                            children: [

                                              Expanded(
                                                child:Column(
                                                  children: [
                                                    Text("Pending ",style: TextStyle( color: Colors.lightBlue.shade900,fontWeight: FontWeight.bold)),
                                                    Text("${authProvider.pending}"),
                                                  ],
                                                ),
                                              ),

                                              Expanded(
                                                child:  Column(
                                                  children: [
                                                    Text("Cancel ",style: TextStyle( color: Colors.lightBlue.shade900,fontWeight: FontWeight.bold)),
                                                    Text("${authProvider.cancel}"),
                                                  ],
                                                ),
                                              )

                                            ],
                                          )

                                        ],
                                      ),
                                    )
                                ),
                              )

                             ],
                          )
                      )
                  ),

                ],
              ),
            );

          },
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [

              DrawerHeader(
                  decoration: BoxDecoration(
                    color:Color(0xff18325e),
                  ),
                  child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Column(
                        children: [
                          Padding(padding: EdgeInsets.only(top: 25.0)),
                          Image.asset('assets/Images/ic_logo_round.png',
                              width: 90, height: 60),
                          Text(
                            'Welcome',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      )
                  )
              ),

              ListTile(
                leading: Image.asset(
                    'assets/Images/home.png', height: 25),
                title: Text(
                  'Dashboard',
                  style: TextStyle(color: Color(0xff18325e), fontSize: 18),
                ),

                onTap: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Dashboard()),
                  );
                },
              ),

              titlelist(),

              ListTile(
                leading: Image.asset(
                    'assets/Images/delivery.png', height: 25),
                title: Text(
                  'Assign Details',
                  style: TextStyle(color: Color(0xff18325e), fontSize: 18),
                ),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => DeliveryAssign()));
                },
              ),

              ListTile(
                leading: Image.asset(
                    'assets/Images/delivery.png', height: 25),
                title: Text(
                  'Delivery Details',
                  style: TextStyle(color: Color(0xff18325e), fontSize: 18),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(_createRoute());

                },
              ),

              ListTile(
                leading: Image.asset(
                    'assets/Images/delivery.png', height: 25),
                title: Text(
                  'Inventory Details',
                  style: TextStyle(color: Color(0xff18325e), fontSize: 18),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => Inventorydetails()));

                },
              ),

              ListTile(
                leading: Image.asset(
                    'assets/Images/logoff.png', height: 25),
                title: Text(
                  'Logout',
                  style: TextStyle(color: Color(0xff18325e), fontSize: 18),
                ),
                onTap: () {

                 // logout(authprovider);

                },
              ),

            ],
          ),
        ),

      ),
    );

  }

  Widget titlelist() {
    return new Column(
      children: [

        for (int i=0; i<1; i++)
          for(int j=0; j<menu_id.length; j++)
            ExpansionTile(title: Text(
              menu_name[j],
              style: TextStyle(color:Color(0xff18325e),fontSize: 18),
            ),
              children: [
                for(int b=0;b<sub_menu.length;b++)
                  if(parent_id[b]==menu_id[j])
                    Padding(
                      padding: EdgeInsets.only(left: 40),
                      child: Align(
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/Images/dot.png',
                                width: 7,
                                height: 7,
                              ),
                              Padding(padding: EdgeInsets.only(left: 10,top: 10)),
                              Text(sub_menu[b]),

                            ],
                          )
                      ),
                    ),
              ],
            )

      ],

    );
  }

}

Route _createRoute() {

  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => DeliveryData(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      const curve = Curves.ease;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  );
}


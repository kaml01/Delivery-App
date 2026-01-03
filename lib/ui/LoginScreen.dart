import 'package:crm_flutter/Routes/RoutesName.dart';
import 'package:crm_flutter/ui/connectivity_provider.dart';
import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'dart:io';
import 'dart:ui';
import 'dart:async';
import '../Helper/AuthProvider.dart';

class LoginScreen extends StatefulWidget {

  @override
  State<StatefulWidget> createState() {
    return LoginScreenState();
  }

}

class LoginScreenState extends State<LoginScreen> {

  bool is_Hidden = true;
  final _formKey = GlobalKey<FormState>();
  TextEditingController username = TextEditingController();
  TextEditingController password = TextEditingController();
  late ExpandableController categoryController;
  late StreamSubscription<InternetConnectionStatus> listener;
  var InternetStatus = "Unknown";
  var contentmessage = "Unknown";

  Future<bool> _onBackPressed() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) =>
      new AlertDialog(
        title: new Text('Are you sure?'),
        content: new Text('Do you want to exit App ?'),
        actions: <Widget>[
          Row(
            children: [

              Expanded(child: new GestureDetector(
                  onTap: () => Navigator.of(context).pop(false),
                  child: Padding(padding: EdgeInsets.all(5),
                    child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xff18325e),
                          borderRadius:
                          BorderRadius.all(Radius.circular(15.0)),
                        ),
                        width: double.infinity,
                        height: 40,

                        child: Align(
                            alignment: Alignment.center,
                            child: Text("No",
                              style: TextStyle(color: Colors.white),)
                        )

                    ),)


              ),),

              Expanded(child: new GestureDetector(
                  onTap: () => exit(0),
                  child: Padding(
                      padding: EdgeInsets.all(5),
                      child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xff18325e),
                            borderRadius:
                            BorderRadius.all(Radius.circular(15.0)),
                          ),
                          width: double.infinity,
                          height: 40,

                          child: Align(
                              alignment: Alignment.center,
                              child: Text("Yes",
                                style: TextStyle(color: Colors.white),)
                          )
                      )
                  )
              ),)

            ],
          )

        ],
      ),
    ) ?? false;
  }

  Widget roundedButton(String buttonLabel, Color bgColor, Color textColor) {
    var loginBtn = new Container(
      padding: EdgeInsets.all(5.0),
      alignment: FractionalOffset.center,
      decoration: new BoxDecoration(
        color: bgColor,
        borderRadius: new BorderRadius.all(const Radius.circular(10.0)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF696969),
            offset: Offset(1.0, 6.0),
            blurRadius: 0.001,
          ),
        ],
      ),
      child: Text(
        buttonLabel,
        style: new TextStyle(
            color: textColor, fontSize: 20.0, fontWeight: FontWeight.bold),
      ),
    );
    return loginBtn;
  }

  @override
  void initState() {
    super.initState();
    checkConnection(context);
    categoryController = ExpandableController(initialExpanded: false);
  }

  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: false,
      onPopInvoked : (didPop){
        _onBackPressed();
      },
      child: Scaffold(
        backgroundColor:Colors.grey[100],
        body:Consumer<AuthProvider>(
          builder: (context, authprovider ,child){
              return Consumer<ConnectivityProvider>(
                  builder: (context,connect,child){
                    return Container(
                      width: double.infinity,
                      margin: EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [

                          Container(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Login",
                              style: TextStyle(
                                color: Color(0xff18325e),
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          Container(
                            margin: EdgeInsets.only(top: 10),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Please login to continue",
                              style: TextStyle(
                                color: Color(0xff18325e),
                                fontSize: 15,
                              ),
                            ),
                          ),

                          Form(
                            key: _formKey,
                            child: Column(
                              children: [

                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: Colors.grey[300],
                                  ),
                                  margin: EdgeInsets.only(top: 20),
                                  child: TextFormField(
                                    controller: username,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter username';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      prefixIcon: Icon(Icons.account_circle_sharp),
                                      hintText: 'Username',
                                    ),
                                  ),
                                ),

                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color: Colors.grey[300],
                                  ),
                                  margin: EdgeInsets.only(top: 20),
                                  child: TextFormField(
                                    controller: password,
                                    obscureText: is_Hidden,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter password';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      prefixIcon: Icon(Icons.lock),
                                      suffixIcon: InkWell(
                                        onTap: _togglePasswordView,
                                        child: Icon(is_Hidden ? Icons.visibility_off : Icons.visibility),
                                      ),
                                      hintText: 'Password',
                                    ),
                                  ),
                                ),

                                GestureDetector(
                                  onTap: () {
                                    dologin(authprovider);
                                  },
                                  child: Container(
                                    margin: EdgeInsets.only(top: 35),
                                    width: double.infinity,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: Color(0xff18325e),
                                      borderRadius: BorderRadius.circular(15.0),
                                    ),
                                    child: Center(
                                      child: authprovider.isLoading?CircularProgressIndicator(
                                        color: Colors.white,
                                      ):Text(
                                        "LOGIN",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),

                              ],
                            ),
                          ),

                        ],
                      ),
                    );
              });
           },
         )
       ),
    );
  }

  Future<void> dologin(AuthProvider auth) async{

    if (_formKey.currentState!.validate()) {

        final isConnected = await InternetConnectionChecker().hasConnection;

        if (!isConnected) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("No internet connection. Please check your settings.")),
          );
          return;
        }
        var result = await auth.login(username.text, password.text);
        print("results ${result['status']}");
        if (result['status'] == true) {
          Navigator.pushReplacementNamed(context, RoutesName.dashboard);
        } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'])),
        );

      }

    }

    // auth.login(username.text, password.text).then((response){
    //
    //   if(response['message']=="Success"){
    //
    //     User user = response['user'];
    //
    //     Provider.of<Userpreferences>(context, listen: false).saveUser(user);
    //
    //     Fluttertoast.showToast(
    //         msg: "Logged In Successfully",
    //         toastLength: Toast.LENGTH_SHORT,
    //         gravity: ToastGravity.BOTTOM,
    //         timeInSecForIosWeb: 1,
    //         backgroundColor: Colors.black,
    //         textColor: Colors.white,
    //         fontSize: 16.0);
    //
    //     Navigator.pushNamed(context, RoutesName.dashboard);
    //
    //     setState(() {
    //       _isLoading = false;
    //     });
    //
    //   }else{
    //
    //     Fluttertoast.showToast(
    //         msg: "Please check your credentials",
    //         toastLength: Toast.LENGTH_SHORT,
    //         gravity: ToastGravity.BOTTOM,
    //         timeInSecForIosWeb: 1,
    //         backgroundColor: Colors.black,
    //         textColor: Colors.white,
    //         fontSize: 16.0);
    //
    //     setState(() {
    //       _isLoading = false;
    //     });
    //
    //   }
    //
    //   // if(rs['message']=="Successfull"){
    //   //
    //   //   //Navigator.pushNamed(context, RoutesName.dashboard);
    //   //
    //   // }else{
    //   //
    //   //   Fluttertoast.showToast(
    //   //     msg: "Logged In Successfully",
    //   //     toastLength: Toast.LENGTH_SHORT,
    //   //     gravity: ToastGravity.BOTTOM,
    //   //     timeInSecForIosWeb: 1,
    //   //     backgroundColor: Colors.black,
    //   //     textColor: Colors.white,
    //   //     fontSize: 16.0);
    //   //
    //   // }
    //
    // }).catchError((error) {
    //   print('Error: $error');
    // });

  }

  @override
  void dispose() {
    super.dispose();
  }

  void _togglePasswordView() {
    setState(() {
      is_Hidden = !is_Hidden;
    });
  }

  checkConnection(BuildContext context) async {

    listener = InternetConnectionChecker().onStatusChange.listen((status) {
      switch (status) {
        case InternetConnectionStatus.connected:
          InternetStatus = "Connected to the Internet";
          contentmessage = "Connected to the Internet";
          _showDialog(InternetStatus, contentmessage, context);
          break;
        case InternetConnectionStatus.disconnected:
          InternetStatus = "You are disconnected to the Internet. ";
          contentmessage = "Please check your internet connection";
          _showDialog(InternetStatus, contentmessage, context);
          break;
      }
    });
    return await InternetConnectionChecker().connectionStatus;

  }

  void _showDialog(String title, String content, BuildContext context) async {

    if(content=="Please check your internet connection"){

      SharedPreferences prefs = await SharedPreferences.getInstance();

      if(prefs.getBool("intenet")==true){
        prefs.clear();
      }else{

        prefs.setBool("intenet",true);
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                  title: new Text("Message"),
                  content: new Text(content),
                  actions: <Widget>[
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text("Close"),
                    )

                  ]
              );
            }
        );

      }
    }

  }

}









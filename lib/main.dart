import 'package:crm_flutter/Helper/AuthProvider.dart';
import 'package:crm_flutter/Helper/UserPreferences.dart';
import 'package:crm_flutter/ui/connectivity_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Routes/Routes.dart';
import 'Routes/RoutesName.dart';

void main() {
  runApp(new MyApp());
}

class MyApp extends StatelessWidget{

  @override
  Widget build(BuildContext context) {
    return MultiProvider(providers: [
      ChangeNotifierProvider(create: (_)=>
          ConnectivityProvider()),
      ChangeNotifierProvider<AuthProvider>(create: (_)=>
        AuthProvider(),
      ),
      ChangeNotifierProvider<Userpreferences>(create: (_)=>
          Userpreferences(),
      )
    ],
      child: MaterialApp(
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: RoutesName.splashscreen,
        onGenerateRoute: Routes.generateRoute,
       )
     );
  }

}



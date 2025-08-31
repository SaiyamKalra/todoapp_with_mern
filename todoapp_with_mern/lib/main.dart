import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoapp_with_mern/dashboard_page.dart';
import 'package:todoapp_with_mern/login_page.dart';
// import 'package:todoapp_with_mern/login_page.dart';
// import 'package:todoapp_with_mern/register_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  runApp(MainApp(token: prefs.getString('token')));
}

class MainApp extends StatelessWidget {
  final token;
  const MainApp({@required this.token, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: (token != null && !JwtDecoder.isExpired(token) == false)
          ? DashboardPage(token: token)
          : LoginPage(),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todoapp_with_mern/config.dart';
import 'package:todoapp_with_mern/dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();
  bool _isNotValidate = false;
  late SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    initSharedPref();
  }

  void initSharedPref() async {
    prefs = await SharedPreferences.getInstance();
  }

  @override
  void dispose() {
    super.dispose();
    emailController.dispose();
    passwordController.dispose();
  }

  Future<void> loginUser() async {
    if (emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      var regbody = {
        'email': emailController.text,
        'password': passwordController.text,
      };
      var response = await http.post(
        Uri.parse(login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(regbody),
      );
      var jsonResponse = jsonDecode(response.body);
      // print(response);
      if (jsonResponse['status']) {
        var myToken = jsonResponse['token'];
        await prefs.setString('token', myToken);
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardPage(token: myToken),
          ),
        );
      } else {
        print('some error occured');
      }
    } else {
      setState(() {
        _isNotValidate = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Email'),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: 'email',
                border: OutlineInputBorder(),
              ),
            ),
            Text('Password'),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(
                hintText: 'password',
                border: OutlineInputBorder(),
              ),
            ),
            GestureDetector(
              onTap: () => {loginUser()},
              child: Container(
                decoration: BoxDecoration(border: Border.all()),
                child: Text('Login'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
